-module(your_own_supervisor).
-export([start/2, children/1, stop/1]).

%% Runs each Fun of [{Name, Fun}] in a process of its own. If one ends, it's started again a second later.
%% Returns the supervisor's pid.
start(_Clock, _Children) -> ?___.

%% [{Name, Pid}] of those that are running at the moment.
children(_Supervisor) -> ?___.

%% Ends all of them, and the supervisor. ok, when everybody is gone.
stop(_Supervisor) -> ?___.
