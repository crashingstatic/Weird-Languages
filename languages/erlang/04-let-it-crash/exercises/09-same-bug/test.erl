-module(test).
-export([questions/0]).
-import(same_bug, [bug/1, groups/1]).

questions() -> [
    {"The same crash, twice. The same bug?",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> checkout([{pizza, 1}]) end),
         bug(A) =:= bug(B)
     end, true},
    {"Two crashes that have nothing in common",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> page(0, [tea, pie]) end),
         bug(A) =:= bug(B)
     end, false},
    {"Nobody knows what a pizza costs, or soup. The same bug?",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> checkout([{soup, 2}]) end),
         bug(A) =:= bug(B)
     end, true},
    {"Someone buys a pizza. Someone delivers a pizza. The same bug?",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> deliver(pizza, home()) end),
         bug(A) =:= bug(B)
     end, false},
    {"An address without a street, and one without a town. The same bug?",
     fun() ->
         A = crash(fun() -> deliver(tea, [{town, oslo}]) end),
         B = crash(fun() -> deliver(tea, [{street, "Dock Road"}]) end),
         bug(A) =:= bug(B)
     end, false},
    {"The pizza is the first thing in the basket, or the fourth. The same bug?",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> checkout([{tea, 1}, {pie, 2}, {tea, 3}, {pizza, 1}]) end),
         bug(A) =:= bug(B)
     end, true},
    {"Someone pays for a pizza. Someone wants the money back. The same bug?",
     fun() ->
         A = crash(fun() -> checkout([{pizza, 1}]) end),
         B = crash(fun() -> refund([{pizza, 1}]) end),
         bug(A) =:= bug(B)
     end, true},
    {"Page 0, and page 9 of 2. The same bug?",
     fun() ->
         A = crash(fun() -> page(0, [tea, pie]) end),
         B = crash(fun() -> page(9, [tea, pie]) end),
         bug(A) =:= bug(B)
     end, true},
    {"Page 9 of 2, and winner number 9 of 2. The same bug?",
     fun() ->
         A = crash(fun() -> page(9, [tea, pie]) end),
         B = crash(fun() -> winner(9, [ann, bob]) end),
         bug(A) =:= bug(B)
     end, false},
    {"Somebody killed it, so nobody knows where it was",
     fun() -> bug({killed, []}) =:= bug({killed, []}) end, true},
    {"1,000 reports came in overnight. How often did each bug happen?",
     fun() -> [length(Group) || Group <- groups(reports())] end, [400, 250, 200, 100, 49, 1]}
].

%% The report of a crash.
crash(Fun) -> try Fun() of Value -> {no_crash, Value} catch _:Reason:Stack -> {Reason, Stack} end.

%% A night's reports, well mixed.
reports() ->
    Crashes =
        [fun() -> checkout(tea(N rem 7) ++ [{item(N), 1}]) end || N <- lists:seq(1, 300)] ++
        [fun() -> refund([{item(N), N}]) end || N <- lists:seq(1, 100)] ++
        [fun() -> page(N * 10, [tea, pie]) end || N <- lists:seq(0, 249)] ++
        [fun() -> deliver(item(N), home()) end || N <- lists:seq(1, 200)] ++
        [fun() -> deliver(tea, [{town, N}]) end || N <- lists:seq(1, 100)] ++
        [fun() -> deliver(pie, [{street, N}]) end || N <- lists:seq(1, 49)] ++
        [fun() -> winner(3, [ann, bob]) end],
    Mixed = lists:sort([{N * 7919 rem 1009, Fun} || {N, Fun} <- lists:enumerate(Crashes)]),
    [crash(Fun) || {_, Fun} <- Mixed].

tea(N) -> lists:duplicate(N, {tea, 1}).
item(N) -> {new_item, N}.
home() -> [{street, "Mill Lane 3"}, {town, paris}].

%% ---------------------------------------------------------------- the shop's program, with its bugs

checkout(Basket) ->
    Sum = total(Basket),
    {pay, Sum}.

refund(Basket) ->
    Sum = total(Basket),
    {pay_back, Sum}.

total([{Item, Count} | Rest]) ->
    {ok, Price} = price(Item),
    Price * Count + total(Rest);
total([]) -> 0.

price(tea) -> {ok, 3};
price(pie) -> {ok, 5};
price(Item) -> {error, {no_price, Item}}.

deliver(Item, Address) ->
    {ok, Price} = price(Item),
    {street, Street} = lists:keyfind(street, 1, Address),
    {town, Town} = lists:keyfind(town, 1, Address),
    {parcel, Item, Price, Street, Town}.

page(Number, Items) ->
    Item = lists:nth(Number, Items),
    {page, Number, Item}.

winner(Number, Names) ->
    Name = lists:nth(Number, Names),
    {congratulations, Name}.
