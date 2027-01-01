-module(test).
-export([questions/0]).
-import(frames, [new/0, feed/2]).

questions() -> [
    {"One packet", fun() -> {Packets, _} = feed(<<1, 7, 0, 2, "hi">>, new()), Packets end, [{7, <<"hi">>}]},
    {"Two packets in one piece, and one without a body",
     fun() -> {Packets, _} = feed(<<1, 7, 0, 2, "hi", 1, 9, 0, 0, 1, 7, 0, 3, "you">>, new()), Packets end,
     [{7, <<"hi">>}, {9, <<>>}, {7, <<"you">>}]},
    {"Nothing", fun() -> {Packets, _} = feed(<<>>, new()), Packets end, []},
    {"Half a packet",
     fun() -> {Packets, _} = feed(<<1, 7, 0, 2, "h">>, new()), Packets end, []},
    {"One and a half, and then the rest",
     fun() ->
         {One, R} = feed(<<1, 7, 0, 2, "hi", 1, 7, 0>>, new()),
         {Two, _} = feed(<<3, "you">>, R),
         {One, Two}
     end, {[{7, <<"hi">>}], [{7, <<"you">>}]}},
    {"One byte at a time",
     fun() -> one_by_one(<<1, 7, 0, 2, "hi", 1, 7, 0, 3, "you">>) end, [{7, <<"hi">>}, {7, <<"you">>}]},
    {"300 bytes, one at a time",
     fun() -> [{7, Body}] = one_by_one(<<1, 7, 300:16, (binary:copy(<<"x">>, 300))/binary>>), byte_size(Body) end, 300},
    {"Another version", fun() -> feed(<<2, 7, 0, 2, "hi">>, new()) end, crash},
    {"Another version, after a good packet",
     fun() -> feed(<<1, 7, 0, 2, "hi", 8, 7, 0, 2, "hi">>, new()) end, crash},
    {"The first byte is enough to know", fun() -> feed(<<2>>, new()) end, crash}
].

%% Feeds each byte alone, and returns all packets.
one_by_one(Bytes) -> one_by_one(Bytes, new()).
one_by_one(<<Byte, Rest/binary>>, R) -> {Packets, R1} = feed(<<Byte>>, R), Packets ++ one_by_one(Rest, R1);
one_by_one(<<>>, _) -> [].
