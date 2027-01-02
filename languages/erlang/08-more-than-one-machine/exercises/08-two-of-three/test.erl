-module(test).
-export([questions/0]).
-import(two_of_three, [start/1, write/3, read/2]).
-import(lab, [within/2, at_once/1]).

questions() -> [
    {"Nobody has written", fun() -> C = copies(), read(line(), C) end, none},
    {"Write, write, read",
     fun() -> C = copies(), write(line(), C, old), write(line(), C, new), read(line(), C) end, new},
    {"Ann was away during the last write. Now she's back, and Bob is away",
     fun() ->
         [Ann, Bob, _] = C = copies(),
         write(line(), C, old),
         away([Ann]),
         write(line(), C, new),
         away([Bob]),
         read(line(), C)
     end, new},
    {"One is away during a write, and one during the read after it, in all nine ways",
     fun() ->
         C = copies(),
         [begin away([W]), write(line(), C, {W, R}), away([R]), read(line(), C) =:= {W, R} end || W <- C, R <- C]
     end, lists:duplicate(9, true)},
    {"Cleo was away when the new value came. Then Ann gets an old message, and Bob goes away",
     fun() ->
         [Ann, Bob, Cleo] = C = copies(),
         late([Ann]),
         write(line(), C, old),
         late([]),
         away([Cleo]),
         write(line(), C, new),
         the_late_ones_arrive(),
         away([Bob]),
         read(line(), C)
     end, new},
    {"Two are away. Does read wait?",
     fun() -> [_, Bob, Cleo] = C = copies(), away([Bob, Cleo]), within(500, fun() -> read(line(), C) end) end, too_long},
    {"Two are away. Does write wait?",
     fun() -> [_, Bob, Cleo] = C = copies(), away([Bob, Cleo]), within(500, fun() -> write(line(), C, a) end) end, too_long},
    {"Two are away, and everything else arrives twice. Does read wait?",
     fun() ->
         [_, Bob, Cleo] = C = copies(),
         away([Bob, Cleo]),
         twice(),
         within(500, fun() -> read(line(), C) end)
     end, too_long},
    {"Two were away for a while",
     fun() ->
         [_, Bob, Cleo] = C = copies(),
         away([Bob, Cleo]),
         Test = self(),
         spawn(fun() -> Test ! {read, read(line(), C)} end),
         timer:sleep(100),
         away([]),
         receive {read, Value} -> Value end
     end, none},
    {"The writer dies after it has sent N messages. Then one reads without Bob, and another without Ann. For which N "
     "does the second get an older value than the first?",
     fun() ->
         [N || N <- lists:seq(1, 12), begin
             [Ann, Bob, _] = C = copies(),
             write(line(), C, old),
             writer_dies_after(N, C, new),
             away([Bob]),
             First = read(line(), C),
             away([Ann]),
             {First, read(line(), C)} =:= {new, old}
         end]
     end, []},
    {"10 readers, while somebody writes 1 to 20, and messages overtake each other. Does a reader ever go back?",
     fun() ->
         C = copies(),
         write(line(), C, 0),
         mixed_up(),
         Writer = fun() -> [write(line(), C, N) || N <- lists:seq(1, 20)], never end,
         Reader = fun() -> goes_back([read(line(), C) || _ <- lists:seq(1, 6)]) end,
         lists:usort(at_once([Writer | lists:duplicate(10, Reader)]))
     end, [never]}
].

goes_back(Values) -> case lists:sort(Values) of Values -> never; _ -> Values end.

%% Three copies, and a network between them and everybody else
copies() ->
    whereis(network) =/= undefined andalso begin exit(whereis(network), kill), true = lab:gone(whereis(network)) end,
    register(network, spawn(fun() -> network(#{away => [], late => [], held => [], fate => normal}) end)),
    [start(line()) || _ <- [ann, bob, cleo]].

line() -> fun(To, Message) -> network ! {send, self(), To, Message}, ok end.

%% From now on, exactly these are away, or get their messages late. Or everything arrives twice, or mixed up.
away(Who) -> network(away, Who).
late(Who) -> network(late, Who).
twice() -> network(fate, twice).
mixed_up() -> network(fate, mixed_up).
the_late_ones_arrive() -> network(held, []).

network(What, Value) -> network ! {set, self(), What, Value}, receive {network, ok} -> ok end.

writer_dies_after(N, Copies, Value) ->
    {Test, Round} = {self(), make_ref()},
    network(fate, {loses_after, N, Copies, fun() -> Test ! {Round, over} end}),
    {Writer, Ref} = spawn_monitor(fun() -> write(line(), Copies, Value) end),
    receive {'DOWN', Ref, _, _, _} -> ok; {Round, over} -> exit(Writer, kill) end,
    network(fate, normal).

network(#{away := Away, late := Late, held := Held, fate := Fate} = S) ->
    receive
        {set, From, What, Value} ->
            From ! {network, ok},
            What =:= held andalso [To ! Message || {To, Message} <- lists:reverse(Held)],
            network(S#{What := Value});
        {send, From, To, Message} ->
            case lists:member(To, Away) orelse lists:member(From, Away) of
                true -> network(S);
                false ->
                    case lists:member(To, Late) of
                        true -> network(S#{held := [{To, Message} | Held]});
                        false -> network(happens(Fate, From, To, Message, S))
                    end
            end
    end.

happens(normal, _, To, Message, S) -> To ! Message, S;
happens(twice, _, To, Message, S) -> To ! Message, To ! Message, S;
happens({loses_after, N, Copies, Over}, From, To, Message, S) ->
    case lists:member(From, Copies) of
        true -> To ! Message, S;
        false when N > 0 -> To ! Message, S#{fate := {loses_after, N - 1, Copies, Over}};
        false -> Over(), S
    end;
%% Every fifth message, on average, has to wait until ten others have overtaken it.
happens(mixed_up, _, To, Message, #{held := Held} = S) ->
    {Arrive, Wait} = lists:partition(fun({N, _, _}) -> N =:= 0 end, [{N - 1, T, M} || {N, T, M} <- Held]),
    [T ! M || {_, T, M} <- Arrive],
    case rand:uniform(5) of
        1 -> S#{held := [{10, To, Message} | Wait]};
        _ -> To ! Message, S#{held := Wait}
    end.
