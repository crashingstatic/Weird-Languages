-module(make_them_wait).
-export([new/1, add/2, take/1]).

%% The queue always answers at once: full, or empty. What to do then is up to the caller.
new(Room) -> spawn(fun() -> queue(Room, []) end).

queue(Room, Items) ->
    receive
        {Who, {add, _}} when length(Items) =:= Room ->
            Who ! {self(), full},
            queue(Room, Items);
        {Who, {add, Item}} ->
            Who ! {self(), ok},
            queue(Room, Items ++ [Item]);
        {Who, take} when Items =:= [] ->
            Who ! {self(), empty},
            queue(Room, Items);
        {Who, take} ->
            Who ! {self(), {item, hd(Items)}},
            queue(Room, tl(Items))
    end.

ask(Queue, Question) ->
    Queue ! {self(), Question},
    receive {Queue, Answer} -> Answer end.

%% A short break before the next try, so that nobody keeps the processor busy.
add(Queue, Item) ->
    case ask(Queue, {add, Item}) of
        ok -> ok;
        full -> timer:sleep(10), add(Queue, Item)
    end.

take(Queue) ->
    case ask(Queue, take) of
        {item, Item} -> Item;
        empty -> timer:sleep(10), take(Queue)
    end.
