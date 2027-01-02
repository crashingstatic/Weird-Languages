-module(frames).
-export([new/0, feed/2]).

%% What one side sends, the other side receives.
new() -> nothing.

feed(Bytes, Receiver) -> {packets(Bytes), Receiver}.

packets(<<1, Type, Length:16, Body:Length/binary, Rest/binary>>) -> [{Type, Body} | packets(Rest)];
packets(_) -> [].
