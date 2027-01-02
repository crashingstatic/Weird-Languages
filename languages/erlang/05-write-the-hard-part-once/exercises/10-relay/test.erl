-module(test).
-export([questions/0]).
-import(relay, [start/2]).
-import(lab, [wait/1, gate/0]).

questions() -> [
    {"Ann talks to Bob",
     fun() ->
         Port = relay(#{}), Ann = login(Port, "ann"), Bob = login(Port, "bob"),
         say(Ann, "hi"), A = hear(Bob),
         say(Bob, "hello"), {A, hear(Ann)}
     end, {"ann: hi", "bob: hello"}},
    {"Ann talks, and then asks for the time. What does she hear, and what does Bob?",
     fun() ->
         Port = relay(#{<<"/time">> => fun(Name) -> <<"noon, ", Name/binary>> end}),
         Ann = login(Port, "ann"), Bob = login(Port, "bob"),
         [say(Ann, Text) || Text <- ["hi", "/time", "bye"]],
         {hear(Ann), hear(Bob), hear(Bob)}
     end, {"noon, ann", "ann: hi", "ann: bye"}},
    {"The wrong password",
     fun() ->
         Eve = connect(relay(#{})), say(Eve, "ann"), say(Eve, "abcd"),
         [hear(Eve) || _ <- [1, 2, 3, 4]]
     end, ["name?", "password?", "no", closed]},
    {"Cat sends everything at once",
     fun() ->
         Port = relay(#{}), Ann = login(Port, "ann"), Cat = connect(Port),
         ok = gen_tcp:send(Cat, [packet("cat"), packet("1234"), packet("hi, everybody")]),
         hear(Ann)
     end, "cat: hi, everybody"},
    {"Ann sends half a packet, and has to answer the phone. Bob and Cat go on",
     fun() ->
         Port = relay(#{}), [Ann, Bob, Cat] = [login(Port, Name) || Name <- ["ann", "bob", "cat"]],
         <<Half:3/binary, Rest/binary>> = packet("back again"),
         ok = gen_tcp:send(Ann, Half),
         say(Bob, "hi"), First = {hear(Ann), hear(Cat)},
         ok = gen_tcp:send(Ann, Rest),
         {First, hear(Bob), hear(Cat)}
     end, {{"bob: hi", "bob: hi"}, "ann: back again", "ann: back again"}},
    {"Ann is gone. Can the others talk?",
     fun() ->
         Port = relay(#{}), [Ann, Bob, Cat] = [login(Port, Name) || Name <- ["ann", "bob", "cat"]],
         gen_tcp:close(Ann),
         say(Bob, "hi"), A = hear(Cat),
         say(Cat, "hello"), {A, hear(Bob)}
     end, {"bob: hi", "cat: hello"}},
    {"Ann's command crashes",
     fun() ->
         Port = relay(#{<<"/crash">> => fun(_) -> error(a_bug) end}),
         [Ann, Bob, Cat] = [login(Port, Name) || Name <- ["ann", "bob", "cat"]],
         say(Ann, "/crash"), A = hear(Ann),
         say(Bob, "hi"), {A, hear(Cat)}
     end, {closed, "bob: hi"}},
    {"Ann's command never ends. Can Bob and Cat talk?",
     fun() ->
         Me = self(),
         Port = relay(#{<<"/forever">> => fun(_) -> Me ! it_runs, wait(gate()) end}),
         [Ann, Bob, Cat] = [login(Port, Name) || Name <- ["ann", "bob", "cat"]],
         say(Ann, "/forever"), receive it_runs -> ok end,
         say(Bob, "hi"), hear(Cat)
     end, "bob: hi"},
    {"Nobody knows whether Eve's password is right. Does Ann get a greeting?",
     fun() ->
         Me = self(),
         Port = start(fun(<<"eve">>, _) -> Me ! it_runs, wait(gate()); (_, _) -> true end, here()),
         Eve = connect(Port), say(Eve, "eve"), say(Eve, "1234"), receive it_runs -> ok end,
         Ann = connect(Port), hear(Ann)
     end, "name?"},
    {"Eve sends a packet of another type",
     fun() ->
         Port = relay(#{}), [Ann, Bob, Eve] = [login(Port, Name) || Name <- ["ann", "bob", "eve"]],
         ok = gen_tcp:send(Eve, <<1, 9, 0, 0>>), E = hear(Eve),
         say(Ann, "hi"), {E, hear(Bob)}
     end, {closed, "ann: hi"}},
    {"100 clients",
     fun() ->
         Port = relay(#{}), Ann = login(Port, "ann"),
         Others = [login(Port, "bob") || _ <- lists:seq(2, 100)],
         say(Ann, "hi"), lists:uniq([hear(Other) || Other <- Others])
     end, ["ann: hi"]}
].

%% A relay whose password is 1234
relay(Commands) -> start(fun(_, Password) -> Password =:= <<"1234">> end, maps:merge(here(), Commands)).
here() -> #{<<"/here">> => fun(_) -> <<"yes">> end}.

connect(Port) -> {ok, Socket} = gen_tcp:connect({127, 0, 0, 1}, Port, [binary, {active, false}]), Socket.

%% Connects, and waits until this client is in the room: then it gets an answer to a command.
login(Port, Name) ->
    Socket = connect(Port),
    expect("name?", Socket), say(Socket, Name),
    expect("password?", Socket), say(Socket, "1234"),
    expect("welcome, " ++ Name, Socket), say(Socket, "/here"),
    expect("yes", Socket),
    Socket.

expect(Text, Socket) ->
    case hear(Socket) of
        Text -> ok;
        Other -> error({expected, Text, heard, Other})
    end.

packet(Text) -> <<1, 1, (length(Text)):16, (list_to_binary(Text))/binary>>.
say(Socket, Text) -> ok = gen_tcp:send(Socket, packet(Text)).

%% The next text, or closed. Or silence, if nothing comes for two seconds.
hear(Socket) ->
    case gen_tcp:recv(Socket, 4, 2000) of
        {ok, <<1, 1, Length:16>>} -> {ok, Text} = gen_tcp:recv(Socket, Length, 2000), binary_to_list(Text);
        {error, timeout} -> silence;
        {error, _} -> closed
    end.
