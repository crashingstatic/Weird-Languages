-module(watch_from_outside).
-export([reached/2]).

%% reached(Module, Request): {Answer, Functions}. Answer is what Request() returns. Functions are those of
%% this module that it has used on the way, each once, as a sorted list of {Name, Arity}.
