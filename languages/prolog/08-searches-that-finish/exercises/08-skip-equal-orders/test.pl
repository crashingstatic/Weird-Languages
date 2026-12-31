:- use_module(exercise(08/08)).
:- use_module(exercise(03/10)).

% Two steps can swap if they're in different threads, and don't touch the same place, or only read
% it.
swap(step(A, _, Do1), step(B, _, Do2)) :- \+ A = B, \+ clash(Do1, Do2).

clash(write(X), write(X)).
clash(write(X), read(X)).
clash(read(X), write(X)).

% What you can see from outside: which write does each read get, and which write is last?
seen(Order, Seen) :- seen(Order, [], Seen0), sort(Seen0, Seen).

seen([], Written, Written).
seen([step(Who, N, read(X))|Order], Written, [Who/N-From|Seen]) :-
    ( member(X-W, Written) -> From = W ; From = nobody ), seen(Order, Written, Seen).
seen([step(Who, N, write(X))|Order], Written0, Seen) :-
    ( select(X-_, Written0, Written) -> true ; Written = Written0 ),
    seen(Order, [X-Who/N|Written], Seen).

% One thread, from a name and what it does
thread(Who, Dos, Steps) :- thread(Who, 1, Dos, Steps).

thread(_, _, [], []).
thread(Who, N, [Do|Dos], [step(Who, N, Do)|Steps]) :- N1 is N + 1, thread(Who, N1, Dos, Steps).

apart([Ann, Bob]) :-
    thread(ann, [write(a), write(a), read(a)], Ann),
    thread(bob, [write(b), write(b), read(b)], Bob).

race([Ann, Bob]) :- thread(ann, [read(x), write(x)], Ann), thread(bob, [read(x), write(x)], Bob).

busy([Ann, Bob, Cat]) :-
    thread(ann, [write(a), read(x), write(x), read(a)], Ann),
    thread(bob, [write(b), read(x), write(y), read(b)], Bob),
    thread(cat, [write(c), read(y), write(x), read(c)], Cat).

huge([Ann, Bob, Cat, Dan]) :-
    thread(ann, [write(a), write(a), write(x), write(a), read(a)], Ann),
    thread(bob, [write(b), write(b), write(x), write(b), read(b)], Bob),
    thread(cat, [write(c), write(c), write(x), write(c), read(c)], Cat),
    thread(dan, [write(d), write(d), write(x), write(d), read(d)], Dan).

count(Threads, N) :- findall(O, enough_orders(swap, Threads, O), Os), length(Os, N).

% A result that's possible, but doesn't come up in the student's orders
missing(Threads, Result) :-
    findall(R, ( enough_orders(swap, Threads, O), seen(O, R) ), Rs), sort(Rs, Found),
    findall(R, ( every_order(Threads, O), seen(O, R) ), All0), sort(All0, All),
    member(Result, All), \+ memberchk(Result, Found).

question("Is it a possible order of the steps?",
         ( race(Ts), enough_orders(swap, Ts, O), \+ every_order(Ts, O) ), no).
question("How many orders are enough if two threads never meet?", ( apart(Ts), count(Ts, N) ),
         bag(N, [1])).
question("Is a result missing if both read x and write it?", ( race(Ts), missing(Ts, _) ), no).
question("Is a result missing for three busy threads?", ( busy(Ts), missing(Ts, _) ), no).
question("Are 200 of their 34,650 orders enough?", ( busy(Ts), count(Ts, N), N =< 200 ), yes).
question("Can you see every last writer in twelve billion orders?",
         ( huge(Ts),
           findall(Who, ( enough_orders(swap, Ts, O), seen(O, S), member(x-Who/3, S) ), Whos0),
           sort(Whos0, Whos) ),
         bag(Whos, [[ann, bob, cat, dan]])).
