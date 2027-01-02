-module(crew).
-export([run/3]).

%% run(Work, Jobs, #{workers => N, time => Ms, memory => Bytes, tries => N}): for each job, in order,
%% {Job, {ok, Value}} or {Job, {gave_up, Why}}.
