-module(frames).
-export([new/0, feed/2]).

%% new(): a receiver that hasn't received anything.

%% feed(Bytes, Receiver): {[{Type, Body}], Receiver}, with the packets that are complete by now.
