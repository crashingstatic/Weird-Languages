:- use_module(exercise(08/07)).
:- use_module(programs).

% Go through an order, and see if both are inside at the end.
goes_wrong(Lock, Order) :- start(Lock, State), goes_wrong(Order, Lock, State).

goes_wrong([], Lock, State) :- inside(Lock, 1, State), inside(Lock, 2, State).
goes_wrong([Who|Order], Lock, State0) :-
    once(step(Lock, Who, State0, State)), goes_wrong(Order, Lock, State).

question("Can both threads be inside the naive lock?", both_inside(naive), yes).
question("How does it happen?",
         ( once(bad_order(naive, Order)), goes_wrong(naive, Order), length(Order, N) ),
         bag(N, [4])).
question("Can thread 1 get into Peterson's lock?",
         once(( reachable(peterson, S), inside(peterson, 1, S) )), yes).
question("Can both threads be inside Peterson's lock?", both_inside(peterson), no).
question("How many states can it be in?",
         ( findall(S, reachable(peterson, S), Ss), sort(Ss, States), length(States, N) ),
         bag(N, [20])).
question("Is there no bad order for Peterson's lock?", bad_order(peterson, _), no).
question("Can both threads be inside the hurried lock?", both_inside(hurried), yes).
question("How does that happen?",
         ( once(bad_order(hurried, Order)), goes_wrong(hurried, Order), length(Order, N) ),
         bag(N, [6])).
