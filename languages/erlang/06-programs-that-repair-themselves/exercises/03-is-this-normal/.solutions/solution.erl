-module(is_this_normal).
-export([start/0, init/1, run/1]).

start() -> supervisor:start_link(is_this_normal, none).

%% Who comes back, and after what?
init(none) ->
    Flags = #{strategy => one_for_one, intensity => 10, period => 5},     % more about these two in 06
    {ok, {Flags, [
        #{id => web_server, start => {is_this_normal, run, [web_server]}, restart => permanent},
        #{id => backup, start => {is_this_normal, run, [backup]}, restart => transient},
        #{id => forecast, start => {is_this_normal, run, [forecast]}, restart => temporary}
    ]}}.

%% The real ones would do some work. These wait to be told how it went.
web_server() ->
    receive
        {request, From} -> From ! hello, web_server();
        stop -> stopped
    end.

%% A number alone would be a crash with an unusual reason. With shutdown around it, it's a normal end.
backup(Files) ->
    receive
        {copy, _File} -> backup(Files + 1);
        that_was_the_last -> exit({shutdown, Files})
    end.

forecast() ->
    receive
        {weather, Weather} -> Weather
    end.

%% ---------------------------------------------------------------- don't change this

run(Name) ->
    Pid = spawn_link(fun() ->
        case Name of
            web_server -> web_server();
            backup -> backup(0);
            forecast -> forecast()
        end
    end),
    register(Name, Pid),
    {ok, Pid}.
