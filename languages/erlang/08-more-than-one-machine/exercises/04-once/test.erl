-module(test).
-export([questions/0]).
-import(once, [start/3, ask/3]).
-import(lab, [at_once/1]).

questions() -> [
    {"Ann pays 10",
     fun() -> Send = network([]), Bank = bank(Send), ask(Send, Bank, {pay, 10}), ask(Send, Bank, paid) end, 10},
    {"Ann pays 10, and then 10 again",
     fun() -> Send = network([]), Bank = bank(Send), [ask(Send, Bank, {pay, 10}) || _ <- [1, 2]], ask(Send, Bank, paid) end, 20},
    {"The first three messages get lost",
     fun() -> Send = network([lost, lost, lost]), Bank = bank(Send), ask(Send, Bank, {pay, 10}), ask(Send, Bank, paid) end, 10},
    {"The bank's answer gets lost",
     fun() -> Send = network([arrives, lost]), Bank = bank(Send), ask(Send, Bank, {pay, 10}), ask(Send, Bank, paid) end, 10},
    {"Every message arrives twice",
     fun() -> Send = always(twice), Bank = bank(Send), [ask(Send, Bank, {pay, 10}) || _ <- [1, 2]], ask(Send, Bank, paid) end, 20},
    {"Three tickets, and every second message gets lost at first",
     fun() ->
         Send = network([arrives, lost, arrives, lost, arrives, lost]),
         Machine = start(Send, 1, fun(ticket, N) -> {N, N + 1} end),
         [ask(Send, Machine, ticket) || _ <- [1, 2, 3]]
     end, [1, 2, 3]},
    {"The first request arrives again, much later",
     fun() ->
         Send = network([arrives_and_again_later]),
         Bank = bank(Send),
         ask(Send, Bank, {pay, 10}),
         ask(Send, Bank, {pay, 5}),
         now_it_arrives_again(),
         ask(Send, Bank, paid)
     end, 15},
    {"20 clients pay 1 each, at the same time",
     fun() ->
         Send = always(twice),
         Bank = bank(Send),
         at_once([fun() -> ask(Send, Bank, {pay, 1}) end || _ <- lists:seq(1, 20)]),
         ask(Send, Bank, paid)
     end, 20}
].

bank(Send) -> start(Send, 0, fun({pay, N}, Paid) -> {ok, Paid + N}; (paid, Paid) -> {Paid, Paid} end).

%% What happens to the first messages. All others arrive.
network(Fates) ->
    Count = counters:new(1, []),
    Test = self(),
    fun(To, Message) ->
        counters:add(Count, 1, 1),
        happens(lists:nthtail(min(length(Fates), counters:get(Count, 1) - 1), Fates), To, Message, Test)
    end.
always(Fate) -> Test = self(), fun(To, Message) -> happens([Fate], To, Message, Test) end.

happens([lost | _], _, _, _) -> ok;
happens([twice | _], To, Message, _) -> To ! Message, To ! Message, ok;
happens([arrives_and_again_later | _], To, Message, Test) -> Test ! {later, To, Message}, To ! Message, ok;
happens(_, To, Message, _) -> To ! Message, ok.

now_it_arrives_again() -> receive {later, To, Message} -> To ! Message, ok end.
