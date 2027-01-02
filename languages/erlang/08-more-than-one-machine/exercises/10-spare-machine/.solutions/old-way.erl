-module(spare_machine).
-export([main/0, spare/0, handle/3]).

main() -> [].

spare() -> {waiting, []}.

%% Main has the truth, and sends every new line to spare.
handle(main, {post, Client, Id, Line}, Log) ->
    Entry = {{Client, Id}, Line},
    {[{Client, {done, Id}}, {spare, {copy, Entry}}], add(Entry, Log)};
handle(main, {log, Client, Id}, Log) -> {[{Client, {log, Id, lines(Log)}}], Log};

%% Spare keeps its copy up to date, and is ready to take over.
handle(spare, {copy, Entry}, {Role, Log}) -> {[], {Role, add(Entry, Log)}};
handle(spare, take_over, {_, Log}) -> {[], {in_charge, Log}};
handle(spare, _, {waiting, Log}) -> {[], {waiting, Log}};
handle(spare, {post, Client, Id, Line}, {in_charge, Log}) -> {[{Client, {done, Id}}], {in_charge, add({{Client, Id}, Line}, Log)}};
handle(spare, {log, Client, Id}, {in_charge, Log}) -> {[{Client, {log, Id, lines(Log)}}], {in_charge, Log}}.

add({Id, _} = Entry, Log) ->
    case lists:keymember(Id, 1, Log) of
        true -> Log;
        false -> Log ++ [Entry]
    end.

lines(Log) -> [Line || {_, Line} <- Log].
