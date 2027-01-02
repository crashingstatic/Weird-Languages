-module(monkey).
-export([test/1]).

%% Counts the steps of a normal run first. Then it kills at the beginning, in the middle and at the end.
test(System) ->
    case run(System, 0) of
        {broken, 0} -> {broken, 0};
        {holds, 0} -> holds;
        {holds, Steps} ->
            Results = [run(System, Victim) || Victim <- lists:usort([1, (Steps + 1) div 2, Steps])],
            case [Broken || {broken, _} = Broken <- Results] of
                [First | _] -> First;
                [] -> holds
            end
    end.

run(System, Victim) ->
    Monkey = spawn_link(fun() -> monkey(0, Victim) end),
    Step = fun() -> Monkey ! {step, self()}, receive {Monkey, go_on} -> ok end end,
    Result = cage:run(fun() -> System(Step) end, #{time => 1000, memory => 100_000_000}),
    Monkey ! {how_many, self()},
    Steps = receive {Monkey, N} -> N end,
    case Result of {ok, true} -> {holds, Steps}; _ -> {broken, Victim} end.

monkey(Steps, Victim) ->
    receive
        {step, Pid} when Steps + 1 =:= Victim -> exit(Pid, kill), monkey(Steps + 1, Victim);
        {step, Pid} -> Pid ! {self(), go_on}, monkey(Steps + 1, Victim);
        {how_many, Pid} -> Pid ! {self(), Steps}
    end.
