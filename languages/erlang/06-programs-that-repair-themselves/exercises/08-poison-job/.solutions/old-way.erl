-module(poison_job).
-export([run/3]).

%% All of them, up to three times. If that doesn't work, one after the other, and whatever fails three times
%% is a dead letter.
run(Scan, Files, Limits) ->
    case try_three_times(Scan, Files, Limits, 3) of
        {ok, Verdicts} -> {Verdicts, []};
        _ ->
            Results = [{File, try_three_times(Scan, [File], Limits, 3)} || File <- Files],
            Verdicts = [Verdict || {_, {ok, [Verdict]}} <- Results],
            {Verdicts, [{File, Why} || {File, Why} <- Results, not is_ok(Why)]}
    end.

try_three_times(Scan, Files, Limits, Tries) ->
    case cage:run(fun() -> Scan(Files) end, Limits) of
        {ok, Verdicts} -> {ok, Verdicts};
        Why when Tries =:= 1 -> Why;
        _ -> try_three_times(Scan, Files, Limits, Tries - 1)
    end.

is_ok({ok, _}) -> true;
is_ok(_) -> false.
