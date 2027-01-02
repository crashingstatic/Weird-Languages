-module(journal).
-export([open/1, write/2, close/1]).

%% The file always has the whole list. The journal is a process that knows it, and writes it again each time.
open(File) ->
    Entries = case file:read_file(File) of
        {ok, Bytes} when Bytes =/= <<>> -> binary_to_term(Bytes);
        _ -> []
    end,
    {Entries, spawn_link(fun() -> loop(File, Entries) end)}.

write(Journal, Entry) -> ask(Journal, {write, Entry}).
close(Journal) -> ask(Journal, close).

ask(Journal, Question) ->
    Ref = make_ref(),
    Journal ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

loop(File, Entries) ->
    receive
        {From, Ref, {write, Entry}} ->
            New = Entries ++ [Entry],
            ok = file:write_file(File, term_to_binary(New), [sync]),
            From ! {Ref, ok},
            loop(File, New);
        {From, Ref, close} -> From ! {Ref, ok}
    end.
