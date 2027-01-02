-module(test).
-export([questions/0]).
-import(clean_state, [new/1, ask/2, change/2]).
-import(lab, [gone/1, wait_until/1, within/2]).

questions() -> [
    {"A day at the shop",
     fun() ->
         Till = new([]),
         ok = change(Till, fun(Sales) -> [5 | Sales] end),
         ok = change(Till, fun(Sales) -> [7 | Sales] end),
         ask(Till, fun lists:sum/1)
     end, {ok, 12}},
    {"Somebody asks for something impossible",
     fun() -> Till = new([]), [ask(Till, fun(Sales) -> hd(Sales) end), ask(Till, fun length/1)] end,
     [crashed, {ok, 0}]},
    {"Somebody sells something for \"seven\". What does the boss hear in the evening? And the next day?",
     fun() ->
         Till = new([]),
         ok = change(Till, fun(Sales) -> [5 | Sales] end),
         ok = change(Till, fun(Sales) -> ["seven" | Sales] end),
         Evening = ask(Till, fun lists:sum/1),
         ok = change(Till, fun(Sales) -> [3 | Sales] end),
         {Evening, ask(Till, fun lists:sum/1)}
     end, {crashed, {ok, 3}}},
    {"Somebody kills the process that has the value. Does the till work again?",
     fun() ->
         Till = new([]),
         {ok, Owner} = ask(Till, fun(_) -> self() end),
         exit(Owner, kill),
         true = gone(Owner),
         within(2000, fun() ->
             wait_until(fun() -> ask(Till, fun length/1) =:= {ok, 0} end),
             ok = change(Till, fun(Sales) -> [3 | Sales] end),
             ask(Till, fun lists:sum/1)
         end)
     end, {ok, 3}},
    {"Somebody kills the process that new() returned. Is the one with the value gone, too?",
     fun() ->
         Till = new([]),
         {ok, Owner} = ask(Till, fun(_) -> self() end),
         unlink(Till),
         exit(Till, kill),
         gone(Owner)
     end, true},
    {"Two tills. One of them crashes, and the other one doesn't care",
     fun() ->
         [North, South] = [new([]), new([])],
         [change(Till, fun(Sales) -> [5 | Sales] end) || Till <- [North, South]],
         crashed = ask(North, fun(_) -> error(out_of_paper) end),
         ask(South, fun lists:sum/1)
     end, {ok, 5}}
].
