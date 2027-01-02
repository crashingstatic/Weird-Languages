-module(test).
-export([questions/0]).
-import(epoch, [office/0, become_boss/1, store/0, write/3, read/1]).

questions() -> [
    {"Nobody has written", fun() -> read(store()) end, none},
    {"A boss writes twice",
     fun() -> [Ann] = bosses(1), read(after_writes([{Ann, a}, {Ann, b}])) end, b},
    {"Bob takes over from Ann",
     fun() -> [Ann, Bob] = bosses(2), answers([{Ann, a}, {Bob, b}, {Bob, c}]) end, [ok, ok, ok]},
    {"Bob has taken over and written. Then Ann wakes up",
     fun() -> [Ann, Bob] = bosses(2), answers([{Ann, a}, {Bob, b}, {Ann, late}, {Bob, c}]) end, [ok, ok, not_boss, ok]},
    {"What's in the store then?",
     fun() -> [Ann, Bob] = bosses(2), read(after_writes([{Ann, a}, {Bob, b}, {Ann, late}])) end, b},
    {"Bob fell asleep before he had written anything, and Cleo took over",
     fun() -> [Ann, Bob, Cleo] = bosses(3), answers([{Ann, a}, {Cleo, c}, {Bob, late}]) end, [ok, ok, not_boss]},
    {"Two stores get the same three messages in a different order. What's in them?",
     fun() ->
         [Ann, Bob, Cleo] = bosses(3),
         [read(after_writes([{Ann, a}, {Bob, b}, {Cleo, c}])), read(after_writes([{Cleo, c}, {Ann, a}, {Bob, b}]))]
     end, [c, c]},
    {"1000 bosses, and all but the last one wake up",
     fun() -> Bosses = bosses(1000), Last = lists:last(Bosses), read(after_writes([{Last, last} | [{B, late} || B <- Bosses, B =/= Last]])) end, last}
].

%% The permits of N bosses, one after the other
bosses(N) -> {Permits, _} = lists:mapfoldl(fun(_, Office) -> become_boss(Office) end, office(), lists:seq(1, N)), Permits.

%% Everybody writes a value, one after the other
answers(Writes) -> {Answers, _} = all(Writes), Answers.
after_writes(Writes) -> {_, Store} = all(Writes), Store.
all(Writes) -> lists:mapfoldl(fun({Permit, Value}, Store) -> write(Permit, Value, Store) end, store(), Writes).
