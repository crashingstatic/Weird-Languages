-module(change_the_engine).
-export([upgrade/3]).

%% There must be no moment in which a server works with the new code and its old state. The code is the same
%% for all of them and changes at once, so all of them have to stand still by then. Questions that arrive
%% meanwhile wait in the mailbox.
upgrade(Module, Servers, Load) ->
    [ok = sys:suspend(Server) || Server <- Servers],
    Load(),
    [ok = sys:change_code(Server, Module, old_version, []) || Server <- Servers],
    [ok = sys:resume(Server) || Server <- Servers],
    Servers.
