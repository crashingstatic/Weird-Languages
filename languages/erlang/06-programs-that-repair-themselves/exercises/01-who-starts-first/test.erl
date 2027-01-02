-module(test).
-export([questions/0]).
-import(who_starts_first, [open/1, pay/1, close/1]).
-import(lab, [within/2]).

questions() -> [
    {"Who's ready when the shop opens, and in which order? The music may come at any time",
     fun() ->
         {ok, _} = in_the_morning(),
         [Part || {ready, Part} <- events(), Part =/= music]
     end, [store, till, door]},
    {"Closing time. How long does it take?",
     fun() -> {ok, Shop} = in_the_morning(), within(3000, fun() -> close(Shop), closed end) end, closed},
    {"There were 1000 in the books. Two people pay 10, and three are still inside when the shop closes",
     fun() ->
         {ok, Shop} = in_the_morning(),
         pay(10), pay(10),
         close(Shop),
         [Event || {in_the_books, _} = Event <- events()]
     end, [{in_the_books, 1035}]},
    {"Who has said goodbye, and in which order?",
     fun() ->
         {ok, Shop} = in_the_morning(),
         close(Shop),
         [Part || {gone, Part} <- events()]
     end, [door, till, store]}
].

%% Opens the shop. We hear about everything, and survive if it can't open.
in_the_morning() ->
    process_flag(trap_exit, true),
    Me = self(),
    open(fun(Event) -> Me ! {event, Event} end).

%% What has happened since the last time we asked.
events() -> receive {event, Event} -> [Event | events()] after 0 -> [] end.
