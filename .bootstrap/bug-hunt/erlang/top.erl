-module(top).
-behaviour(supervisor).
-export([start/0, init/1]).
start() -> supervisor:start_link({local, top}, ?MODULE, []).
init([]) -> {ok, {#{intensity => 3, period => 5}, [#{id => server, start => {server, start_link, []}}]}}.
