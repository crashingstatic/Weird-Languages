-module(test).
-export([questions/0]).
-import(too_much_work, [pipeline/2]).
-import(lab, [gate/0, open/1, wait/1, within/2]).

questions() -> [
    {"Three numbers, two stages",
     fun() -> pipeline(numbers(1, 3), [fun(N) -> N * 2 end, fun(N) -> N + 1 end]) end, [3, 5, 7]},
    {"No photos today", fun() -> pipeline(numbers(1, 0), [fun(N) -> N * 2 end]) end, []},
    {"Photo 1 is being sent. Meanwhile, is somebody reading photo 3?",
     fun() ->
         Gate = gate(),
         Reads = fun(3) -> open(Gate), 3; (N) -> N end,
         Shrinks = fun(N) -> N end,
         Sends = fun(1) -> wait(Gate), {sent, 1}; (N) -> {sent, N} end,
         within(2000, fun() -> pipeline(numbers(1, 4), [Reads, Shrinks, Sends]) end)
     end, [{sent, 1}, {sent, 2}, {sent, 3}, {sent, 4}]},
    {"It takes half a second to send the first of 50,000. How many are on their way?",
     fun() ->
         {Results, Most} = most_on_the_way(50_000, [fun quick/1, fun quick/1, fun slow_at_first/1]),
         {length(Results), if Most =< 9 -> nine_or_fewer; true -> Most end}
     end, {50_000, nine_or_fewer}},
    {"Now it's the second of four stages that's slow. How many are on their way?",
     fun() ->
         Stages = [fun quick/1, fun slow_at_first/1, fun quick/1, fun quick/1],
         {Results, Most} = most_on_the_way(50_000, Stages),
         {length(Results), if Most =< 12 -> twelve_or_fewer; true -> Most end}
     end, {50_000, twelve_or_fewer}}
].

%% A Next() for the numbers from From to To.
numbers(From, To) ->
    Counter = counters:new(1, []),
    fun() ->
        counters:add(Counter, 1, 1),
        case From + counters:get(Counter, 1) - 1 of
            N when N =< To -> {item, N};
            _ -> done
        end
    end.

quick(N) -> N.
slow_at_first(1) -> timer:sleep(500), 1;
slow_at_first(N) -> N.

%% Runs the numbers from 1 to Last through the stages. How many were on their way at the worst moment?
most_on_the_way(Last, Stages) ->
    Counter = counters:new(2, []),
    Numbers = numbers(1, Last),
    Next = fun() -> Item = Numbers(), Item =/= done andalso comes_in(Counter), Item end,
    Leaves = fun(N) -> counters:sub(Counter, 1, 1), N end,
    Ends = lists:last(Stages),
    Results = pipeline(Next, lists:droplast(Stages) ++ [fun(N) -> Leaves(Ends(N)) end]),
    {Results, counters:get(Counter, 2)}.

comes_in(Counter) ->
    counters:add(Counter, 1, 1),
    Now = counters:get(Counter, 1),
    Now > counters:get(Counter, 2) andalso counters:put(Counter, 2, Now).
