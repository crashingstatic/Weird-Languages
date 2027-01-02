-module(urgent_first).
-export([start/1, add/2, urgent/2, stop/1]).

%% start(Work): the pid of a worker, which calls Work(Job) for one job after the other.

%% add(Worker, Job): ok, at once.

%% urgent(Worker, Job): ok, at once. This job is done before all ordinary ones.

%% stop(Worker): the jobs that weren't done, in the order in which they'd have been done.
