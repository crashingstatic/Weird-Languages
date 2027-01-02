-module(test).
-export([questions/0]).
-import(shrink, [smaller/2]).

questions() -> [
    {"Ten calls, and four of them matter",
     fun() -> smaller(fails(line()), [undo, add, take, add, undo, add, add, take, undo, add]) end,
     [add, add, take, undo]},
    {"All of them matter", fun() -> smaller(fails(line()), [add, add, take, undo]) end, [add, add, take, undo]},
    {"The line has another bug: it can't say who's first if nobody is there",
     fun() -> smaller(fails(line()), [add, who_is_first, add, add, who_is_first, take, who_is_first, undo]) end,
     [add, add, take, undo]},
    {"And that one alone", fun() -> smaller(fails(line()), [add, take, take, who_is_first, add]) end, [who_is_first]},
    {"A chat. Nobody can talk without a name, and nobody can leave twice",
     fun() -> smaller(fails(chat()), [{name, ann}, {say, "hi"}, {say, "bye"}, leave, leave]) end, [leave, leave]},
    {"Too much on a scale. The message is another one each time",
     fun() -> smaller(fails(scale()), [{put, 3}, {put, 9}, {put, 4}, {put, 90}, {put, 5}]) end, [{put, 90}]},
    {"1,000 calls",
     fun() ->
         Busy = lists:append(lists:duplicate(199, [add, add, undo, take, undo])),
         smaller(fails(line()), Busy ++ [add, add, take, undo, add])
     end, [add, add, take, undo]}
].

%% Fails, for a server
fails({State, Handle}) ->
    fun(Calls) ->
        try lists:foldl(fun(Question, S) -> {_, NewS} = Handle(Question, S), NewS end, State, Calls) of
            _ -> no
        catch
            _:Reason:Stack -> {Reason, Stack}
        end
    end.

%% The waiting line from 05/08, with one question more
line() -> {{[], []}, fun line/2}.
line(add, {Front, Back}) -> {ok, {Front, [x | Back]}};
line(undo, {Front, [_ | Back]}) -> {ok, {Front, Back}};
line(undo, {[], []}) -> {nothing, {[], []}};
line(take, {[X | Front], Back}) -> {X, {Front, Back}};
line(take, {[], []}) -> {empty, {[], []}};
line(take, {[], Back}) -> line(take, {lists:reverse(Back), []});
line(who_is_first, {Front, Back}) -> {first(Front ++ lists:reverse(Back)), {Front, Back}}.

first([X | _]) -> X.

%% Is somebody in, and who? It's new, a name, or gone.
chat() -> {new, fun chat/2}.
chat({name, Name}, new) -> {ok, Name};
chat({say, Text}, Name) -> {said(Name, Text), Name};
chat(leave, gone) -> error(gone_already);
chat(leave, _) -> {ok, gone}.

said(Name, Text) when Name =/= new -> {Name, Text}.

%% It carries 50.
scale() -> {0, fun({put, N}, Sum) -> {ok, weigh(Sum + N)} end}.
weigh(Sum) when Sum > 50 -> error({too_heavy, Sum});
weigh(Sum) -> Sum.
