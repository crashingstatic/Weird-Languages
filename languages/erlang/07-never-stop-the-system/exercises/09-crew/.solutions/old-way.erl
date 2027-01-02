-module(crew).
-export([run/3]).

%% Hand out the jobs in turns, like cards: with two workers, the first one gets jobs 1, 3, 5 and so on. Each
%% worker does its own pile.
run(Work, Jobs, Limits = #{workers := Workers, tries := Tries}) ->
    Me = self(),
    Numbered = lists:enumerate(0, Jobs),
    Pile = fun(Worker) -> [One || {Number, _} = One <- Numbered, Number rem Workers =:= Worker] end,
    Do = fun({Number, Job}) -> Me ! {done, Number, attempt(Work, Job, Limits, Tries)} end,
    [spawn_link(fun() -> lists:foreach(Do, Pile(Worker)) end) || Worker <- lists:seq(0, Workers - 1)],
    [{Job, receive {done, Number, End} -> End end} || {Number, Job} <- Numbered].

attempt(Work, Job, Limits, Tries) ->
    case cage:run(fun() -> Work(Job) end, maps:with([time, memory], Limits)) of
        {ok, Value} -> {ok, Value};
        _ when Tries > 1 -> attempt(Work, Job, Limits, Tries - 1);
        Why -> {gave_up, Why}
    end.
