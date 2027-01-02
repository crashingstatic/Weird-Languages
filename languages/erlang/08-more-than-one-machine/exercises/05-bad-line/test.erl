-module(test).
-export([questions/0]).
-import(bad_line, [sender/1, tick/1, heard/2, receiver/0, arrived/2]).

questions() -> [
    {"Nothing to send", fun() -> handed_out(deliver([], good_line())) end, []},
    {"Five messages on a good line", fun() -> handed_out(deliver([a, b, c, d, e], good_line())) end, [a, b, c, d, e]},
    {"The same message three times", fun() -> handed_out(deliver([ha, ha, ha], good_line())) end, [ha, ha, ha]},
    {"The first two packets get lost", fun() -> handed_out(deliver([a, b, c], line([lost, lost]))) end, [a, b, c]},
    {"The first thing that comes back gets lost", fun() -> handed_out(deliver([a, b, c], loses_an_answer())) end, [a, b, c]},
    {"Everything arrives twice", fun() -> handed_out(deliver([a, b, c, d, e], arrives_twice())) end, [a, b, c, d, e]},
    {"Later packets are faster", fun() -> handed_out(deliver([a, b, c, d, e], line([30, 20, 10, 5, 1]))) end, [a, b, c, d, e]},
    {"100 bad lines. On which ones does something go wrong?",
     fun() -> [I || I <- lists:seq(1, 100), handed_out(deliver(lists:seq(1, 30), bad_line(I))) =/= lists:seq(1, 30)] end, []},
    {"100 messages. Are they there after 100 ticks?",
     fun() -> ticks(deliver(lists:seq(1, 100), good_line())) =< 100 end, true},
    {"100 messages on a good line. How many packets does the sender need?",
     fun() -> packets(deliver(lists:seq(1, 100), good_line())) end, 100},
    {"Everything is confirmed. Is the sender silent now?",
     fun() -> silent(deliver(lists:seq(1, 30), bad_line(1))) end, true}
].

%% Runs the clock until nothing has happened for 200 ticks, or for 20000 ticks. A line says for each packet when
%% it arrives: fun(Direction, Number) -> [Delay]. A lost packet has no delays, and a doubled one has two.
deliver(Messages, Line) ->
    clock(#{now => 0, sender => sender(Messages), receiver => receiver(), line => Line, on_the_way => [],
            sent => #{there => 0, back => 0}, out => [], last_out => 0, last_packet => 0}).

clock(#{now := Now, last_packet := Last} = S) when Now > 20000; Now > Last + 200 -> S;
clock(#{now := Now, sender := Sender0} = S) ->
    {Packets, Sender} = tick(Sender0),
    S1 = put_on_line(there, Packets, S#{sender := Sender}),
    {Arriving, Later} = lists:partition(fun({At, _, _}) -> At =< Now end, maps:get(on_the_way, S1)),
    S2 = lists:foldl(fun arrives/2, S1#{on_the_way := Later}, lists:keysort(1, Arriving)),
    clock(S2#{now := Now + 1}).

arrives({_, there, Packet}, #{now := Now, receiver := Receiver0, out := Out, last_out := LastOut} = S) ->
    {Messages, Packets, Receiver} = arrived(Packet, Receiver0),
    put_on_line(back, Packets, S#{receiver := Receiver, out := Out ++ Messages, last_out := case Messages of [] -> LastOut; _ -> Now end});
arrives({_, back, Packet}, #{sender := Sender} = S) -> S#{sender := heard(Packet, Sender)}.

put_on_line(_, [], S) -> S;
put_on_line(Direction, [Packet | Packets], #{now := Now, line := Line, sent := Sent, on_the_way := OnTheWay} = S) ->
    #{Direction := N} = Sent,
    New = [{Now + Delay, Direction, Packet} || Delay <- Line(Direction, N + 1)],
    put_on_line(Direction, Packets, S#{sent := Sent#{Direction := N + 1}, on_the_way := OnTheWay ++ New, last_packet := Now}).

handed_out(#{out := Out}) -> Out.
ticks(#{last_out := Ticks}) -> Ticks.
packets(#{sent := #{there := N}}) -> N.
silent(#{now := Now}) -> Now < 20000.

good_line() -> fun(_, _) -> [10] end.
arrives_twice() -> fun(_, N) -> [10, 11 + N rem 7] end.
loses_an_answer() -> fun(back, 1) -> []; (_, _) -> [10] end.
%% The fates of the sender's first packets: lost, or their delay
line(Fates) ->
    fun(there, N) when N =< length(Fates) -> case lists:nth(N, Fates) of lost -> []; Delay -> [Delay] end;
       (_, _) -> [10]
    end.
%% A fifth of all packets is lost, and a fifth doubled. The same number always makes the same line.
bad_line(I) ->
    fun(Direction, N) ->
        {Luck, S} = rand:uniform_s(5, rand:seed_s(exsss, {I, N, erlang:phash2(Direction)})),
        {A, S1} = rand:uniform_s(10, S),
        {B, _} = rand:uniform_s(10, S1),
        case Luck of 1 -> []; 2 -> [5 + A, 5 + B]; _ -> [5 + A] end
    end.
