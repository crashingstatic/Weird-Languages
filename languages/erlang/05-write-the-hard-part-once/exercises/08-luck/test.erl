-module(test).
-export([questions/0]).
-import(luck, [fails/2, calls/3, find/3]).
-import(lab, [at_once/1, machines/1, within/2]).

questions() -> [
    {"Nothing wrong", fun() -> fails(line(), [add, add, take, take, take, undo]) end, no},
    {"Two more questions, and the third is one too many",
     fun() -> {Reason, [_ | _]} = fails(counter(), [up, up, crash]), Reason end, {at, 2}},
    {"It leaves in another way", fun() -> {Reason, _} = fails(counter(), [up, leave]), Reason end, bye},
    {"What could you ask?",
     fun() ->
         Calls = calls(1, [add, {ticket, 5}, "take"], 200),
         {length(Calls), lists:usort(Calls)}
     end, {200, [add, {ticket, 5}, "take"]}},
    {"100 runs. How many are different, and how many begin in the same way?",
     fun() ->
         Runs = [calls(Run, [add, take, undo], 40) || Run <- lists:seq(1, 100)],
         {length(lists:usort(Runs)), lists:usort([First || [First | _] <- Runs])}
     end, {100, [add, take, undo]}},
    {"Run 17, after the 16 others, and alone. Is it the same?",
     fun() ->
         AfterAll = lists:last([calls(Run, [add, take, undo], 40) || Run <- lists:seq(1, 17)]),
         [Alone] = at_once([fun() -> calls(17, [add, take, undo], 40) end]),
         Alone =:= AfterAll
     end, true},
    {"And on another machine?",
     fun() ->
         [Yours] = machines(1),
         erpc:call(Yours, luck, calls, [17, [add, take, undo], 40]) =:= calls(17, [add, take, undo], 40)
     end, true},
    {"What did they do before the line crashed?",
     fun() ->
         {Run, Calls} = find(line(), [add, take, undo], 1000),
         {Reason, _} = fails(line(), Calls),
         {Reason, length(Calls), Calls =:= calls(Run, [add, take, undo], 40)}
     end, {function_clause, 40, true}},
    {"Which runs before that one crash, too?",
     fun() ->
         {Run, _} = find(rarely(), [a, b, c, d], 1000),
         [Before || Before <- lists:seq(1, Run - 1), fails(rarely(), calls(Before, [a, b, c, d], 40)) =/= no]
     end, []},
    {"10,000 runs, and no bug", fun() -> find(counter(), [up], 10000) end, none}
].

%% The waiting line from PROBLEM.md
line() -> {{[], []}, fun line/2}.
line(add, {Front, Back}) -> {ok, {Front, [x | Back]}};
line(undo, {Front, [_ | Back]}) -> {ok, {Front, Back}};
line(undo, {[], []}) -> {nothing, {[], []}};
line(take, {[X | Front], Back}) -> {X, {Front, Back}};
line(take, {[], []}) -> {empty, {[], []}};
line(take, {[], Back}) -> line(take, {lists:reverse(Back), []}).

counter() -> {0, fun counter/2}.
counter(up, N) -> {N + 1, N + 1};
counter(crash, N) -> error({at, N});
counter(leave, _) -> exit(bye).

%% It crashes after a, b, c, d, a, in that order, with nothing in between. That's rare.
rarely() -> {[], fun rarely/2}.
rarely(Question, Last) ->
    case lists:sublist([Question | Last], 5) of
        [a, d, c, b, a] -> error(found_me);
        NewLast -> {ok, NewLast}
    end.
