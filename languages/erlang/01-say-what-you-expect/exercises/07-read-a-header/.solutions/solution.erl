-module(read_a_header).
-export([read/1, write/2]).

%% {ok, Type, Body}, or error if it isn't exactly one correct packet. Length gets its value in the
%% middle of the pattern, and is already used at its end.
read(<<1, Type, Length:16, Body:Length/binary>>) -> {ok, Type, Body};
read(_) -> error.

%% A packet with this type and body. A number that's too large for its field would lose its
%% first bits without a word.
write(Type, Body) when Type < 256, byte_size(Body) < 65536 ->
    <<1, Type, (byte_size(Body)):16, Body/binary>>.
