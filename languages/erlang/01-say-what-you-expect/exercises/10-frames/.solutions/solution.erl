-module(frames).
-export([new/0, feed/2]).

%% new(): a receiver that hasn't received anything. It's simply the bytes that are left over.
new() -> <<>>.

%% feed(Bytes, Receiver): {[{Type, Body}], Receiver}, with the packets that are complete by now.
feed(Bytes, Left) -> packets(<<Left/binary, Bytes/binary>>, []).

packets(<<1, Type, Length:16, Body:Length/binary, Rest/binary>>, Packets) -> packets(Rest, [{Type, Body} | Packets]);
packets(<<1, _/binary>> = Left, Packets) -> {lists:reverse(Packets), Left};
packets(<<>>, Packets) -> {lists:reverse(Packets), <<>>}.
