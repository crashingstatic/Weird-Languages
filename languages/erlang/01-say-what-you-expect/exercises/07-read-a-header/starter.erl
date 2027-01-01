-module(read_a_header).
-export([read/1, write/2]).

%% {ok, Type, Body}, or error if it isn't exactly one correct packet.
read(_Bytes) -> ?___.

%% A packet with this type and body.
write(_Type, _Body) -> ?___.
