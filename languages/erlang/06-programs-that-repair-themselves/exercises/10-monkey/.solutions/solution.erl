-module(monkey).
-export([test/1]).

test(System) -> test(System, 0).

%% Each run has a new world, and a new monkey that kills whoever makes one particular step. There's no step 0,
%% so the first run shows whether the system works at all.
test(System, Victim) ->
    Monkey = spawn_link(fun() -> monkey(0, Victim) end),
    Step = fun() -> Monkey ! {step, self()}, receive {Monkey, go_on} -> ok end end,
    Result = cage:run(fun() -> System(Step) end, #{time => 1000, memory => 100_000_000}),
    Monkey ! {how_many, self()},
    Steps = receive {Monkey, N} -> N end,
    case Result of
        {ok, true} when Steps < Victim -> holds;     % nobody came that far, so there's nobody left to kill
        {ok, true} -> test(System, Victim + 1);
        _ -> {broken, Victim}
    end.

%% It counts for everybody, so there's only one process that can be the victim.
monkey(Steps, Victim) ->
    receive
        {step, Pid} when Steps + 1 =:= Victim -> exit(Pid, kill), monkey(Steps + 1, Victim);
        {step, Pid} -> Pid ! {self(), go_on}, monkey(Steps + 1, Victim);
        {how_many, Pid} -> Pid ! {self(), Steps}
    end.
