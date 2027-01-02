-module(conversation).
-export([greet/2]).

%% greet(Send, Check): greets one client, in the calling process. Returns {welcome, Name, Packets, Receiver},
%% or goodbye.
