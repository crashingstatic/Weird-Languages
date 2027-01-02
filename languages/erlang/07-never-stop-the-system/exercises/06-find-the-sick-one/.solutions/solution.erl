-module(find_the_sick_one).
-export([sick/1]).

%% One look at each process, and then only the notes matter. If it was asked several times, a process could
%% end in between.
sick(Pids) ->
    Look = fun(Pid) -> process_info(Pid, [status, memory, monitors, current_stacktrace]) end,
    Seen = #{Pid => maps:from_list(Info) || Pid <- Pids, Info <- [Look(Pid)], Info =/= undefined},
    Typical = middle([Memory || #{memory := Memory} <- maps:values(Seen)]),
    WaitsFor = #{Pid => Other || Pid := Info <- Seen, {waits_for, Other} <- [waiting(Info)]},
    [{Pid, loops} || Pid := #{status := Status} <- Seen, Status =/= waiting] ++
    [{Pid, leaks} || Pid := #{memory := Memory} <- Seen, Memory > 100 * Typical] ++
    [{Pid, {waits_for, Other}} || Pid := Other <- WaitsFor, comes_back(Pid, Other, WaitsFor, map_size(Seen))].

%% The one in the middle, and not the average: a single big one would change that.
middle([]) -> 0;
middle(Numbers) -> lists:nth((length(Numbers) + 1) div 2, lists:sort(Numbers)).

%% A monitor alone could also mean that it only watches the other one. Whoever waits for an answer is inside
%% of gen_server:call.
waiting(#{monitors := [{process, Other}], current_stacktrace := Stack}) ->
    case lists:any(fun({Module, Function, _, _}) -> {Module, Function} =:= {gen_server, call} end, Stack) of
        true -> {waits_for, Other};
        false -> nobody
    end;
waiting(_) -> nobody.

%% If we go from one to the next, do we come back to Pid? After as many steps as there are processes, we're
%% in a circle without it.
comes_back(Pid, Pid, _, _) -> true;
comes_back(_, _, _, 0) -> false;
comes_back(Pid, Other, WaitsFor, Steps) ->
    case WaitsFor of
        #{Other := Next} -> comes_back(Pid, Next, WaitsFor, Steps - 1);
        _ -> false
    end.
