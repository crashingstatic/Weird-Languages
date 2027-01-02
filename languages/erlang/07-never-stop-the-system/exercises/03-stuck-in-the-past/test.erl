-module(test).
-export([questions/0]).
-import(stuck_in_the_past, [open/0, visitor/1]).
-import(lab, [wait_until/1]).

questions() -> [
    {"The first day, with two visitors at each gate",
     fun() -> Gates = open(), a_day(Gates), a_day(Gates) end, [2, 2, 2]},
    {"The second day, after the first new version",
     fun() -> Gates = open(), a_day(Gates), new_version(), a_day(Gates) end, [2, 2, 2]},
    {"The third day, after another new version",
     fun() ->
         Gates = open(),
         a_day(Gates), new_version(),
         a_day(Gates), new_version(),
         a_day(Gates)
     end, [3, 3, 3]},
    {"After five nights",
     fun() ->
         Gates = open(),
         [begin a_day(Gates), new_version() end || _ <- lists:seq(1, 5)],
         a_day(Gates)
     end, [6, 6, 6]}
].

%% One visitor for each gate. It's over when all gates are waiting for the next one.
a_day(Gates) ->
    Counts = [visitor(Gate) || Gate <- Gates],
    wait_until(fun() -> lists:all(fun at_rest/1, Gates) end),
    Counts.
at_rest(Gate) -> lists:member(process_info(Gate, status), [{status, waiting}, undefined]).

%% Loads the module again. It does the same as before, but Erlang takes it for a different one, because some
%% bytes that nobody reads are new.
new_version() ->
    {Module, File, Code} = lists:keyfind(stuck_in_the_past, 1, persistent_term:get(course_modules)),
    {ok, Module, Chunks} = beam_lib:all_chunks(Code),
    Something = erlang:unique_integer([positive]),
    {value, {"StrT", Bytes}, Others} = lists:keytake("StrT", 1, Chunks),
    {ok, NewCode} = beam_lib:build_module([{"StrT", <<Bytes/binary, Something:64>>} | Others]),
    code:purge(Module),
    {module, Module} = code:load_binary(Module, File, NewCode),
    ok.
