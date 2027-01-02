-module(recorder).
-export([start/1, story/1, shortest/2]).

%% start(Pid): a recorder for everything that this process is sent from now on. The process doesn't notice.
%% story(Recorder): the messages so far, oldest first.
%% shortest(Recorder, {State, Handle}): the few messages that crash the server in the same way, or no.
