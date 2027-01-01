-module(test).
-export([questions/0]).
-import(read_a_header, [read/1, write/2]).

questions() -> [
    {"A packet", fun() -> read(<<1, 7, 0, 2, "hi">>) end, {ok, 7, <<"hi">>}},
    {"An empty body", fun() -> read(<<1, 7, 0, 0>>) end, {ok, 7, <<>>}},
    {"The length has two bytes",
     fun() -> {ok, 7, Body} = read(<<1, 7, 1, 2, (binary:copy(<<"x">>, 258))/binary>>), byte_size(Body) end, 258},
    {"It says 9 bytes, and has 2", fun() -> read(<<1, 7, 0, 9, "hi">>) end, error},
    {"The header is cut off", fun() -> read(<<1, 7, 0>>) end, error},
    {"Another version", fun() -> read(<<2, 7, 0, 2, "hi">>) end, error},
    {"It says 2 bytes, and has 5", fun() -> read(<<1, 7, 0, 2, "hi, x">>) end, error},
    {"Make one", fun() -> write(7, <<"hi">>) end, <<1, 7, 0, 2, "hi">>},
    {"Make a longer one", fun() -> <<Header:4/binary, _/binary>> = write(7, binary:copy(<<"x">>, 258)), Header end, <<1, 7, 1, 2>>},
    {"A body of 70,000 bytes. Does the header tell the truth?",
     fun() -> write(7, binary:copy(<<"x">>, 70000)) end, crash},
    {"The type has one byte, and 300 doesn't fit", fun() -> write(300, <<"hi">>) end, crash}
].
