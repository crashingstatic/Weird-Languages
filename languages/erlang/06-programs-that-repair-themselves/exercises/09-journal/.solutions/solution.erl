-module(journal).
-export([open/1, write/2, close/1]).

%% The file is a list of records: a length, a checksum and a value. After a power failure, only the last one
%% can be wrong. We cut it off, or else everything that's written after it would be lost later.
open(File) ->
    {ok, Journal} = file:open(File, [read, write, binary]),
    {ok, Bytes} = file:read_file(File),
    {Entries, Rest} = entries(Bytes, []),
    {ok, _} = file:position(Journal, byte_size(Bytes) - byte_size(Rest)),
    ok = file:truncate(Journal),
    {Entries, Journal}.

write(Journal, Entry) ->
    Value = term_to_binary(Entry),
    Length = byte_size(Value),
    ok = file:write(Journal, <<Length:32, (checksum(Length, Value)):32, Value/binary>>),
    ok = file:datasync(Journal).

close(Journal) -> file:close(Journal).

%% {Entries, Rest}, where Rest begins with the first byte that isn't part of a complete and correct record.
entries(<<Length:32, Sum:32, Value:Length/binary, Rest/binary>> = Bytes, Entries) ->
    case checksum(Length, Value) of
        Sum -> entries(Rest, [binary_to_term(Value) | Entries]);
        _ -> {lists:reverse(Entries), Bytes}
    end;
entries(Bytes, Entries) -> {lists:reverse(Entries), Bytes}.

%% The length is part of it. Without it, eight zeros would be a correct record with nothing inside.
checksum(Length, Value) -> erlang:crc32(<<Length:32, Value/binary>>).
