-module(find_the_sick_one).
-export([sick/1]).

%% Ask everyone. Whoever doesn't answer within a second hangs in a loop.
sick(Pids) ->
    Asked = [{Pid, gen_server:send_request(Pid, are_you_there)} || Pid <- Pids],
    Until = {abs, erlang:monotonic_time(millisecond) + 1000},
    [{Pid, loops} || {Pid, Request} <- Asked, gen_server:receive_response(Request, Until) =:= timeout].
