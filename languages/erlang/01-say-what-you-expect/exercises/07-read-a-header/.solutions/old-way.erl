-module(read_a_header).
-export([read/1, write/2]).

%% As in C: check the sizes, then take the bytes by their position.
read(Bytes) when byte_size(Bytes) < 4 -> error;
read(Bytes) ->
    Length = binary:at(Bytes, 2) * 256 + binary:at(Bytes, 3),
    case binary:at(Bytes, 0) =:= 1 andalso byte_size(Bytes) >= 4 + Length of
        true -> {ok, binary:at(Bytes, 1), binary:part(Bytes, 4, Length)};
        false -> error
    end.

write(Type, Body) ->
    Length = byte_size(Body),
    iolist_to_binary([1, Type, (Length div 256) rem 256, Length rem 256, Body]).
