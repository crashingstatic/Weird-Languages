-module(test).
-export([questions/0]).
-import(go_to_the_data, [words/1, most/1, favorite/3]).
-import(lab, [machines/1, traffic/1]).

questions() -> [
    {"How many words are there?", fun() -> words(library()) end, 60000},
    {"The same, with little traffic", fun() -> Machines = library(), little(traffic(fun() -> words(Machines) end)) end, little},
    {"Who has the most?", fun() -> [_, B, _] = Machines = library(), most(Machines) =:= B end, true},
    {"How often do they say Ann's favorite word?", fun() -> favorite(library(), ann, favorites()) end, 300},
    {"The same, with little traffic",
     fun() -> Machines = library(), little(traffic(fun() -> favorite(Machines, ann, favorites()) end)) end, little}
].

%% Three machines with 10,000, 30,000 and 20,000 words
library() ->
    Machines = machines(3),
    [ok = erpc:call(M, persistent_term, put, [text, text(N)]) || {M, N} <- lists:zip(Machines, [10000, 30000, 20000])],
    Machines.
text(N) -> iolist_to_binary(lists:join(" ", [case I rem 200 of 0 -> "moon"; _ -> "something" end || I <- lists:seq(1, N)])).

favorites() -> maps:from_list([{ann, <<"moon">>} | [{I, <<"something else">>} || I <- lists:seq(1, 20000)]]).

little(Bytes) when Bytes < 10000 -> little;
little(Bytes) -> {too_much, Bytes, bytes}.
