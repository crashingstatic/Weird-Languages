-module(test).
-export([questions/0]).
-import(journal, [open/1, write/2, close/1]).
-import(lab, [within/2]).

questions() -> [
    {"There's no file yet", fun() -> with_file(fun(File) -> {Entries, _} = open(File), Entries end) end, []},
    {"Some entries of all kinds. Close it, and open it again",
     fun() -> with_file(fun(File) -> written(all_kinds(), File), entries(File) end) end, all_kinds()},
    {"And again, with another entry each time",
     fun() ->
         with_file(fun(File) -> written([a], File), written([b], File), written([c], File), entries(File) end)
     end, [a, b, c]},
    {"An entry with a picture of 200,000 bytes, and a small one after it",
     fun() ->
         with_file(fun(File) -> written([picture(), small], File), entries(File) =:= [picture(), small] end)
     end, true},
    {"The power fails right after a write, and nobody has closed anything. This is what's in the file",
     fun() ->
         with_file(fun(File) ->
             {[], Journal} = open(File),
             [write(Journal, Entry) || Entry <- [a, b, c]],
             {ok, _} = file:copy(File, File ++ "2"),
             entries(File ++ "2")
         end)
     end, [a, b, c]},
    {"Does a write change anything that was in the file before?",
     fun() ->
         with_file(fun(File) ->
             written([a, b, c], File), {ok, Before} = file:read_file(File),
             written([d], File), {ok, After} = file:read_file(File),
             binary:longest_common_prefix([Before, After]) =/= byte_size(Before)
         end)
     end, false},
    {"The power fails while an entry is written. We try it after each byte. When is something wrong?",
     fun() -> with_file(fun(File) -> power_failures(File, fun nothing/1, fun entries/1, []) end) end, never},
    {"The same, but from that byte on, the file has zeros",
     fun() -> with_file(fun(File) -> power_failures(File, fun zeros/1, fun entries/1, []) end) end, never},
    {"The same, but it has the right bytes, and only one of them is wrong",
     fun() -> with_file(fun(File) -> power_failures(File, fun wrong/1, fun entries/1, []) end) end, never},
    {"After each of these failures, the program goes on, and writes two more entries",
     fun() ->
         with_file(fun(File) ->
             GoesOn = fun(Broken) -> written([more, again], Broken), entries(Broken) end,
             power_failures(File, fun zeros/1, GoesOn, [more, again])
         end)
     end, never},
    {"Somebody uploads a journal of their own, with an entry 'fake', and the power fails just before the "
     "end. We go on with something shorter. What do we find that we haven't written?",
     fun() ->
         with_file(fun(File) ->
             written([fake], File), {ok, Upload} = file:read_file(File),
             Shorter = [binary:copy(<<"x">>, N) || N <- lists:seq(0, 30)],
             lists:append([begin
                 power_fails_at_the_last_byte(File, [a], {upload, Upload, cat}),
                 written([Entry], File),
                 entries(File) -- [a, Entry]
             end || Entry <- Shorter])
         end)
     end, []}
].

all_kinds() -> [{in, 100}, [], "text", <<0, 0, 0, 0>>, #{a => [1.5, {}]}, {in, 100}].
picture() -> binary:copy(<<1, 2, 3, 4>>, 50_000).

entries(File) -> {Entries, Journal} = open(File), close(Journal), Entries.
written(Entries, File) ->
    {_, Journal} = open(File),
    [ok = write(Journal, Entry) || Entry <- Entries],
    ok = close(Journal).

%% A new file with these entries, and all but one byte of the last one.
power_fails_at_the_last_byte(File, Entries, Last) ->
    file:delete(File),
    written(Entries ++ [Last], File),
    {ok, Bytes} = file:read_file(File),
    ok = file:write_file(File, binary:part(Bytes, 0, byte_size(Bytes) - 1)).

%% Writes three entries, and then another one, during which the power fails: once after each of its bytes.
%% Damage says what's in the file instead of the rest. Then returns all entries that it finds, and those of
%% before must be among them. Tail is what it has written itself.
power_failures(File, Damage, Then, Tail) ->
    written([a, b, c], File), {ok, Before} = file:read_file(File),
    written([unlucky], File), {ok, After} = file:read_file(File),
    Old = binary:longest_common_prefix([Before, After]),
    New = byte_size(After) - Old,
    Problems = [{after_byte, N, 'of', New, Found} || N <- lists:seq(0, New),
        <<Written:(Old + N)/binary, Rest/binary>> <- [After],
        Broken <- [<<Written/binary, (Damage(Rest))/binary>>],
        ok <- [file:write_file(File, Broken)],
        Found <- [within(2000, fun() -> Then(File) end)],
        not is_fine(Found, Broken =:= After, Tail)],
    case Problems of [] -> never; [First | _] -> First end.

%% The new entry may be there or not. If all of its bytes are right, it must be.
is_fine(Found, IsComplete, Tail) ->
    Found =:= [a, b, c, unlucky | Tail] orelse (not IsComplete andalso Found =:= [a, b, c | Tail]).

nothing(_) -> <<>>.
zeros(Bytes) -> <<0:(bit_size(Bytes))>>.
wrong(<<>>) -> <<>>;
wrong(<<Byte, Bytes/binary>>) -> <<(255 - Byte), Bytes/binary>>.

%% Runs Fun with the name of a file in a new folder, and removes the folder afterward.
with_file(Fun) ->
    Folder = filename:join(os:getenv("TMPDIR", "/tmp"), "course-journal-" ++ os:getpid()),
    file:del_dir_r(Folder),
    ok = file:make_dir(Folder),
    try Fun(filename:join(Folder, "journal")) after file:del_dir_r(Folder) end.
