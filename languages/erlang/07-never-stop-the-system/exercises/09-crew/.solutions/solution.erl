-module(crew).
-export([run/3]).

%% run(Work, Jobs, #{workers => N, time => Ms, memory => Bytes, tries => N}): for each job, in order,
%% {Job, {ok, Value}} or {Job, {gave_up, Why}}.
%%
%% A job that has failed is work that creates more work: the same job, with one try less. And each job has a
%% number, because two of them may be equal.
run(Work, Jobs, Limits = #{workers := Workers, tries := Tries}) ->
    Items = [{Number, Job, Tries} || {Number, Job} <- lists:enumerate(Jobs)],
    Results = crawl:crawl(fun(Item) -> try_it(Work, Item, Limits) end, Items, Workers),
    Ends = maps:from_list([End || {done, End} <- Results]),
    [{Job, maps:get(Number, Ends)} || {Number, Job} <- lists:enumerate(Jobs)].

%% {Result, MoreItems}, as crawl wants it.
try_it(Work, {Number, Job, Tries}, Limits) ->
    case cage:run(fun() -> Work(Job) end, maps:with([time, memory], Limits)) of
        {ok, Value} -> {{done, {Number, {ok, Value}}}, []};
        _ when Tries > 1 -> {failed, [{Number, Job, Tries - 1}]};
        Why -> {{done, {Number, {gave_up, Why}}}, []}
    end.
