-module(test).
-export([questions/0]).
-import(conversation, [greet/2]).
-import(frames, [new/0, feed/2]).
-import(lab, [gate/0, open/1, wait/1, within/2]).

questions() -> [
    {"Ann logs in",
     fun() ->
         Ann = client(fun check/2),
         <<"name?">> = hears(Ann), says(Ann, <<"ann">>),
         <<"password?">> = hears(Ann), says(Ann, <<"1234">>),
         {hears(Ann), result(Ann)}
     end, {<<"welcome, ann">>, {<<"ann">>, [], []}}},
    {"The wrong password",
     fun() ->
         Eve = client(fun check/2),
         <<"name?">> = hears(Eve), says(Eve, <<"ann">>),
         <<"password?">> = hears(Eve), says(Eve, <<"abcd">>),
         {hears(Eve), result(Eve)}
     end, {<<"no">>, goodbye}},
    {"Ann's answers come one byte at a time",
     fun() ->
         Ann = client(fun check/2),
         [Ann ! {bytes, <<Byte>>} || <<Byte>> <= <<(text(<<"ann">>))/binary, (text(<<"1234">>))/binary>>],
         {hears(Ann), hears(Ann), hears(Ann), result(Ann)}
     end, {<<"name?">>, <<"password?">>, <<"welcome, ann">>, {<<"ann">>, [], []}}},
    {"Everything at once, and one and a half chat messages. Who gets them?",
     fun() ->
         Ann = client(fun check/2),
         [Name, Password, Hi] = [text(T) || T <- [<<"ann">>, <<"1234">>, <<"hi!">>]],
         Ann ! {bytes, <<Name/binary, Password/binary, Hi/binary, 1, 1, 0>>},
         result(Ann)
     end, {<<"ann">>, [{1, <<"hi!">>}], [{1, <<"bye">>}]}},
    {"The chat message comes together with the name",
     fun() ->
         Ann = client(fun check/2),
         Ann ! {bytes, <<(text(<<"ann">>))/binary, 1, 1, 0>>},
         Ann ! {bytes, <<4, "1234", (text(<<"hi!">>))/binary, (text(<<"anyone?">>))/binary, 1, 1, 0>>},
         result(Ann)
     end, {<<"ann">>, [{1, <<"hi!">>}, {1, <<"anyone?">>}], [{1, <<"bye">>}]}},
    {"Messages from other processes come first. What's still there afterward?",
     fun() ->
         Ann = client(fun check/2),
         Ann ! {say, bob, "hi"}, says(Ann, <<"ann">>), Ann ! {say, cat, "hi"}, says(Ann, <<"1234">>),
         {<<"ann">>, [], []} = result(Ann),
         other_mail(Ann)
     end, [{say, bob, "hi"}, {say, cat, "hi"}]},
    {"Ann's password takes forever to check. Can Bob log in?",
     fun() ->
         Ann = client(fun(<<"ann">>, _) -> wait(gate()) end),
         says(Ann, <<"ann">>), says(Ann, <<"1234">>),
         <<"name?">> = hears(Ann), <<"password?">> = hears(Ann),
         Bob = client(fun(<<"bob">>, _) -> true end),
         says(Bob, <<"bob">>), says(Bob, <<"1234">>),
         result(Bob)
     end, {<<"bob">>, [], []}},
    {"1,000 clients. Each has said a name, and now the last one logs in first",
     fun() ->
         Clients = [client(fun(_, _) -> true end) || _ <- lists:seq(1, 1000)],
         [says(C, <<"ann">>) || C <- Clients],
         [begin says(C, <<"1234">>), {<<"ann">>, [], []} = result(C) end || C <- lists:reverse(Clients)],
         all_in
     end, all_in},
    {"A packet of type 2 instead of a name",
     fun() -> Eve = client(fun check/2), Eve ! {bytes, <<1, 2, 0, 3, "ann">>}, result(Eve) end, crash},
    {"Something that isn't a packet, in the middle of the password",
     fun() -> Eve = client(fun check/2), says(Eve, <<"ann">>), Eve ! {bytes, <<7>>}, result(Eve) end, crash}
].

check(Name, Password) -> Name =:= <<"ann">> andalso Password =:= <<"1234">>.

text(Text) -> <<1, 1, (byte_size(Text)):16, Text/binary>>.

%% A process that calls greet, and tells us what it sends, and how it ends. Then it waits.
client(Check) ->
    Me = self(),
    {Pid, _} = spawn_monitor(fun() ->
        Client = self(),
        Me ! {result, Client, greet(fun(Bytes) -> Me ! {sent, Client, Bytes}, ok end, Check)},
        receive {other_mail, Me} -> Me ! {mail, Client, mail()} end
    end),
    Pid.

mail() -> receive Message -> [Message | mail()] after 0 -> [] end.

%% What the client sends to the relay.
says(Client, Text) -> Client ! {bytes, text(Text)}, ok.

%% The next text that the relay sends to this client.
hears(Client) -> hears(Client, new()).
hears(Client, Receiver) ->
    receive
        {sent, Client, Bytes} ->
            case feed(Bytes, Receiver) of
                {[{1, Text}], _} -> Text;
                {[], Next} -> hears(Client, Next)
            end;
        {'DOWN', _, _, Client, Why} -> crashed(Why)
    after 2000 -> silence end.

%% goodbye, or {Name, Packets, MorePackets}. If half a packet came during the greeting, the client sends the rest now.
result(Client) ->
    receive
        {result, Client, {welcome, Name, Packets, Receiver}} -> {Name, Packets, rest(Receiver)};
        {result, Client, Other} -> Other;
        {'DOWN', _, _, Client, Why} -> crashed(Why)
    after 2000 -> still_greeting end.

%% Is there half a packet in this receiver? Then here's the other half.
rest(Receiver) ->
    try feed(<<3, "bye">>, Receiver) of {Packets, _} -> Packets
    catch _:_ -> {[], _} = feed(<<>>, Receiver), [] end.

other_mail(Client) -> Client ! {other_mail, self()}, receive {mail, Client, Mail} -> Mail end.

crashed({Why, [{_, _, _, _} | _] = Stack}) -> erlang:raise(error, Why, Stack);
crashed(Why) -> exit(Why).
