-module(test).
-export([questions/0]).
-import(the_long_report, [start/1, sell/2, report/1]).
-import(lab, [gate/0, open/1, wait/1, wait_until/1, within/2]).

questions() -> [
    {"Receipts", fun() -> S = start(fun length/1), [sell(S, Item) || Item <- [tea, milk, tea]] end, [1, 2, 3]},
    {"A report", fun() -> S = start(fun lists:reverse/1), sell(S, tea), sell(S, milk), report(S) end, [milk, tea]},
    {"The shop is still there after a report",
     fun() -> S = start(fun length/1), sell(S, tea), {report(S), sell(S, milk), report(S)} end, {1, 2, 2}},
    {"The manager waits for a report. Can anybody buy something?",
     fun() ->
         Gate = gate(),
         S = start(fun(Items) -> wait(Gate), Items end),
         someone(fun() -> report(S) end),
         within(1000, fun() -> sell(S, tea) end)
     end, 1},
    {"Tea is sold while the report is being made. What's in it?",
     fun() ->
         Gate = gate(),
         S = start(fun(Items) -> wait(Gate), Items end),
         sell(S, milk),
         Manager = someone(fun() -> report(S) end),
         Receipt = within(1000, fun() -> sell(S, tea) end),
         open(Gate),
         {Receipt, got(Manager), report(S)}
     end, {2, [milk], [milk, tea]}},
    {"Two people want a report, and the first one takes forever",
     fun() ->
         S = start(fun([milk]) -> forever(); (Items) -> Items end),
         sell(S, milk),
         someone(fun() -> report(S) end),
         within(1000, fun() -> sell(S, tea), report(S) end)
     end, [milk, tea]}
].

%% Somebody else does this, and now waits for an answer. got says what they got.
someone(Fun) ->
    Me = self(),
    Someone = spawn(fun() ->
        {Pid, Ref} = spawn_monitor(fun() -> exit({got, Fun()}) end),
        wait_until(fun() -> process_info(Pid, status) =:= {status, waiting} end),
        Me ! {self(), waits},
        receive {'DOWN', Ref, _, _, {got, Answer}} -> receive {what, Who} -> Who ! {self(), Answer} end end
    end),
    receive {Someone, waits} -> Someone end.
got(Someone) -> Someone ! {what, self()}, receive {Someone, Answer} -> Answer end.

forever() -> receive never -> ok end.
