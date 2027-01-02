-module(test).
-export([questions/0]).
-import(crawl, [crawl/3]).
-import(lab, [gate/0, open/1, wait/1, within/2, gone/1]).

questions() -> [
    {"Three pages",
     fun() -> Work = fun(1) -> {1, [2, 3]}; (N) -> {N, []} end, lists:sort(crawl(Work, [1], 2)) end, [1, 2, 3]},
    {"Nothing to do", fun() -> crawl(fun(N) -> {N, []} end, [], 3) end, []},
    {"Each item leads to the next one",
     fun() -> lists:sort(crawl(fun(N) -> {N, [N + 1 || N < 50]} end, [1], 3)) =:= lists:seq(1, 50) end, true},
    {"One worker, and 1,000 items",
     fun() -> lists:sort(crawl(fun(N) -> {N, []} end, lists:seq(1, 1000), 1)) =:= lists:seq(1, 1000) end, true},
    {"The first item takes a second. It leads to three that can only be done together",
     fun() ->
         Meeting = meeting(3),
         Work = fun(0) -> timer:sleep(1000), {0, [1, 2, 3]}; (N) -> meet(Meeting), {N, []} end,
         within(3000, fun() -> lists:sort(crawl(Work, [0], 3)) end)
     end, [0, 1, 2, 3]},
    {"Ten items for three workers. How many are worked on at once?",
     fun() ->
         Room = room(), Gate = gate(),
         Work = fun(N) -> enter(Room), wait(Gate), leave(Room), {N, []} end,
         spawn(fun() -> timer:sleep(1000), open(Gate) end),
         10 = length(crawl(Work, lists:seq(1, 10), 3)),
         most_at_once(Room)
     end, 3},
    {"Is anybody still there when it's over?",
     fun() ->
         Book = visitors_book(),
         crawl(fun(N) -> sign(Book), {N, []} end, [1, 2, 3], 2),
         [gone(Worker) || Worker <- who_was_here(Book)]
     end, [true, true, true]}
].

%% Whoever comes to a meeting of N waits until N are there.
meeting(N) ->
    spawn(fun() ->
        Here = [receive {here, Who} -> Who end || _ <- lists:seq(1, N)],
        [Who ! {begin_now, self()} || Who <- Here]
    end).
meet(Meeting) -> Meeting ! {here, self()}, receive {begin_now, Meeting} -> ok end.

%% A room that remembers how many were in it at the same time, at most
room() -> spawn(fun() -> room(0, 0) end).
room(Inside, Most) ->
    receive
        {enter, Who} -> Who ! {self(), ok}, room(Inside + 1, max(Most, Inside + 1));
        {leave, Who} -> Who ! {self(), ok}, room(Inside - 1, Most);
        {most, Who} -> Who ! {self(), Most}, room(Inside, Most)
    end.
enter(Room) -> ask(Room, enter).
leave(Room) -> ask(Room, leave).
most_at_once(Room) -> ask(Room, most).
ask(Process, What) -> Process ! {What, self()}, receive {Process, Answer} -> Answer end.

%% Everyone who signs it is in there.
visitors_book() -> spawn(fun() -> book([]) end).
book(Names) ->
    receive
        {sign, Who} -> Who ! {self(), ok}, book([Who | Names]);
        {names, Who} -> Who ! {self(), Names}, book(Names)
    end.
sign(Book) -> ask(Book, sign).
who_was_here(Book) -> ask(Book, names).
