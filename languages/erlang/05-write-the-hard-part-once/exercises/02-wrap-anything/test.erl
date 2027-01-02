-module(test).
-export([questions/0]).
-import(wrap_anything, [counted/1, undoable/1]).

questions() -> [
    {"How many questions?", fun() -> ask_all(counted(up()), [up, look, up, calls]) end, [1, 1, 2, 3]},
    {"The question itself doesn't count",
     fun() -> ask_all(counted(up()), [calls, calls, up, calls, calls]) end, [0, 0, 1, 1, 1]},
    {"Another server",
     fun() -> ask_all(counted(words()), [{add, "a"}, {add, "b"}, calls, text]) end, [ok, ok, 2, "ab"]},
    {"Undo", fun() -> ask_all(undoable(up()), [up, up, undo, look, up]) end, [1, 2, ok, 1, 2]},
    {"Undo, twice", fun() -> ask_all(undoable(up()), [up, up, up, undo, undo, look]) end, [1, 2, 3, ok, ok, 1]},
    {"Nothing to take back", fun() -> ask_all(undoable(up()), [undo, up, undo, undo, up]) end, [ok, 1, ok, ok, 1]},
    {"Looking doesn't change anything",
     fun() -> ask_all(undoable(up()), [up, up, look, look, undo, look]) end, [1, 2, 2, 2, ok, 1]},
    {"Undo, in another server",
     fun() -> ask_all(undoable(words()), [{add, "a"}, {add, "b"}, undo, {add, "c"}, text]) end, [ok, ok, ok, ok, "ac"]},
    {"Counted and undoable",
     fun() -> ask_all(counted(undoable(up())), [up, up, undo, look, calls]) end, [1, 2, ok, 1, 4]},
    {"Undoable and counted",
     fun() -> ask_all(undoable(counted(up())), [up, up, undo, calls]) end, [1, 2, ok, 1]}
].

%% Two servers
up() -> {0, fun(up, N) -> {N + 1, N + 1}; (look, N) -> {N, N} end}.
words() -> {"", fun({add, More}, Text) -> {ok, Text ++ More}; (text, Text) -> {Text, Text} end}.

%% Starts a server, and asks it one question after the other.
ask_all({State, Handle}, Questions) ->
    Server = spawn(fun() -> loop(State, Handle) end),
    [ask(Server, Question) || Question <- Questions].
ask(Server, Question) ->
    Server ! {self(), Question},
    receive {Server, Answer} -> Answer after 1000 -> no_answer end.
loop(State, Handle) ->
    receive
        {Who, Question} -> {Answer, NewState} = Handle(Question, State), Who ! {self(), Answer}, loop(NewState, Handle)
    end.
