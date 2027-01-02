-module(poison_job).
-export([run/3]).

run(_, [], _) -> {[], []};
run(Scan, [File], Limits) -> alone(Scan, File, Limits, 3);
run(Scan, Files, Limits) ->
    case cage:run(fun() -> Scan(Files) end, Limits) of
        {ok, Verdicts} -> {Verdicts, []};
        _ ->
            %% Whatever it was, it's in one of the halves, or it has to do with both. We don't have to know.
            {First, Second} = lists:split(length(Files) div 2, Files),
            {Verdicts1, Dead1} = run(Scan, First, Limits),
            {Verdicts2, Dead2} = run(Scan, Second, Limits),
            {Verdicts1 ++ Verdicts2, Dead1 ++ Dead2}
    end.

%% Only here do we know which file it was. And only if it happens again and again, it's the file's fault.
alone(Scan, File, Limits, Tries) ->
    case cage:run(fun() -> Scan([File]) end, Limits) of
        {ok, Verdicts} -> {Verdicts, []};
        Why when Tries =:= 1 -> {[], [{File, Why}]};
        _ -> alone(Scan, File, Limits, Tries - 1)
    end.
