-module(change_the_engine).
-export([upgrade/3]).

%% Stop the old ones, and start new ones with the state that they had.
upgrade(Module, Servers, Load) ->
    States = [sys:get_state(Server) || Server <- Servers],
    [gen_server:stop(Server) || Server <- Servers],
    Load(),
    [begin {ok, New} = gen_server:start(Module, State, []), New end || State <- States].
