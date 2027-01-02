-module(cage).
-export([run/2]).

%% run(Fun, #{time => Ms, memory => Bytes}): what Fun returned, or how it ended. Afterward, nothing that it
%% has started is still there.
