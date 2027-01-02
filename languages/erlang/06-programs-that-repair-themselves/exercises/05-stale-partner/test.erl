-module(test).
-export([questions/0]).
-import(stale_partner, [start/1, sell/1, shown/1, come_in/0, visitors/0]).
-import(lab, [calm/0, frozen/2, within/2, wait_until/1]).

questions() -> [
    {"There are ten loaves of bread, and two are sold",
     fun() -> start(count(shelf(10))), sell(bread), sell(bread), calm(), shown(bread) end, 8},
    {"The stock is busy. What's on the screen?",
     fun() ->
         start(count(shelf(10))), calm(),
         frozen(whereis(stock), fun() -> within(1000, fun() -> shown(bread) end) end)
     end, 10},
    {"Two are sold, one is stolen, and the stock dies. It counts again. What's on the screen?",
     fun() ->
         Shelf = shelf(10),
         start(count(Shelf)), sell(bread), sell(bread),
         now_there_are(7, Shelf), dies(stock),
         shown(bread)
     end, 7},
    {"And after another sale?",
     fun() ->
         Shelf = shelf(10),
         start(count(Shelf)), sell(bread), sell(bread),
         now_there_are(7, Shelf), dies(stock),
         sell(bread), calm(), shown(bread)
     end, 6},
    {"Two are sold, and the screen dies. What's on the new one, and what after another sale?",
     fun() ->
         start(count(shelf(10))), sell(bread), sell(bread),
         dies(screen), Now = shown(bread),
         sell(bread), calm(), {Now, shown(bread)}
     end, {8, 7}},
    {"The screen dies. How often has somebody gone through the shelves?",
     fun() -> Shelf = shelf(10), start(count(Shelf)), dies(screen), how_often_counted(Shelf) end, 1},
    {"Three come in, and the stock dies. How many have come in?",
     fun() -> start(count(shelf(10))), come_in(), come_in(), come_in(), dies(stock), visitors() end, 3},
    {"Three come in, and the screen dies",
     fun() -> start(count(shelf(10))), come_in(), come_in(), come_in(), dies(screen), visitors() end, 3},
    {"One is sold, 'visitors' dies, one comes in. Visitors, the screen, and how often the stock was counted",
     fun() ->
         Shelf = shelf(10),
         start(count(Shelf)), sell(bread),
         dies(visitors), come_in(),
         {visitors(), shown(bread), how_often_counted(Shelf)}
     end, {1, 9, 1}}
].

%% A shelf with this much bread on it. It also remembers how often somebody has counted.
shelf(Bread) -> Shelf = counters:new(2, []), now_there_are(Bread, Shelf), Shelf.
now_there_are(Bread, Shelf) -> counters:put(Shelf, 1, Bread).
count(Shelf) -> fun() -> counters:add(Shelf, 2, 1), #{bread => counters:get(Shelf, 1)} end.
how_often_counted(Shelf) -> counters:get(Shelf, 2).

%% Kills this process, and waits until there's a new one and everything has settled down.
dies(Name) ->
    Old = whereis(Name),
    exit(Old, kill),
    within(1000, fun() -> wait_until(fun() -> not lists:member(whereis(Name), [Old, undefined]) end) end),
    calm().
