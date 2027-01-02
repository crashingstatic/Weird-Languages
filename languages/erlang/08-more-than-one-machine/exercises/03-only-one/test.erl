-module(test).
-export([questions/0]).
-import(only_one, [start/2]).
-import(lab, [machines/1, at_once/1, cut/2, gone/1]).

questions() -> [
    {"One machine starts it",
     fun() -> {Answer, Pid} = start(printer, fun work/0), {Answer, Pid =:= global:whereis_name(printer)} end, {started, true}},
    {"A second one comes later", fun() -> {started, Pid} = start(printer, fun work/0), start(printer, fun work/0) =:= {already, Pid} end, true},
    {"Two machines at the same moment",
     fun() ->
         [A, B] = machines(2),
         Work = says_so(self()),
         Answers = at_once([fun() -> start_on(A, printer, Work) end, fun() -> start_on(B, printer, Work) end]),
         [{already, P1}, {started, P2}] = lists:sort(Answers),
         {P1 =:= P2, at_work()}
     end, {true, 1}},
    {"It died. Start it again",
     fun() ->
         {started, First} = start(printer, fun work/0),
         exit(First, kill),
         true = gone(First),
         {Answer, Second} = start(printer, fun work/0),
         {Answer, Second =/= First}
     end, {started, true}},
    {"Two machines that can't reach each other",
     fun() ->
         [A, B] = machines(2),
         cut(A, B),
         [element(1, start_on(M, printer, fun work/0)) || M <- [A, B]]
     end, [started, started]}
].

work() -> receive stop -> ok end.

start_on(Machine, Name, Work) -> erpc:call(Machine, only_one, start, [Name, Work]).

%% Work that reports to the test, and how many have done so within half a second
says_so(Test) -> fun() -> Test ! at_work, work() end.
at_work() -> receive at_work -> 1 + at_work() after 500 -> 0 end.
