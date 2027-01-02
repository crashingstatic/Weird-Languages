-module(make_them_wait).
-export([new/1, add/2, take/1]).

%% new(Room): an empty queue for Room items.
new(Room) -> spawn(fun() -> queue(Room, [], [], []) end).

%% add(Queue, Item): ok, once the item is in the queue.
add(Queue, Item) -> ask(Queue, {add, Item}).

%% take(Queue): the oldest item, once there is one.
take(Queue) -> ask(Queue, take).

ask(Queue, Question) ->
    Queue ! {self(), Question},
    receive {Queue, Answer} -> Answer end.

%% There are three lines: the items, whoever wants to take one, and whoever wants to add one. Everybody who
%% comes stands in line first. The queue only looks at the next message when it can't help anyone.
queue(Room, [Item | Items], [Taker | Takers], Adders) ->
    Taker ! {self(), Item},
    queue(Room, Items, Takers, Adders);
queue(Room, Items, Takers, [{Adder, Item} | Adders]) when length(Items) < Room ->
    Adder ! {self(), ok},
    queue(Room, Items ++ [Item], Takers, Adders);
queue(Room, Items, Takers, Adders) ->
    receive
        {Who, take} -> queue(Room, Items, Takers ++ [Who], Adders);
        {Who, {add, Item}} -> queue(Room, Items, Takers, Adders ++ [{Who, Item}])
    end.
