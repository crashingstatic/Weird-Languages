-module(find_the_sick_one).
-export([sick/1]).

%% [{Pid, loops | leaks | {waits_for, Other}}]: which of these processes are sick, and what's wrong with
%% them? Nobody is asked, and nobody notices.
sick(_Pids) -> ?___.
