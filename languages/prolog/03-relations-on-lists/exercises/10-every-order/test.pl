:- use_module(exercise(03/10)).

deposits([[read(ann), write(ann, 10)], [read(bob), write(bob, 5)]]).

count(Threads, N) :- findall(x, every_order(Threads, _), Xs), length(Xs, N).

% Three threads of eight steps, and a log in which they take turns.
long_threads([[a1, a2, a3, a4, a5, a6, a7, a8], [b1, b2, b3, b4, b5, b6, b7, b8],
              [c1, c2, c3, c4, c5, c6, c7, c8]]).
long_log([a1, b1, c1, a2, b2, c2, a3, b3, c3, a4, b4, c4,
          a5, b5, c5, a6, b6, c6, a7, b7, c7, a8, b8, c8]).

question("In which orders can [a, b] and [c] run?", every_order([[a, b], [c]], O),
         set(O, [[a, b, c], [a, c, b], [c, a, b]])).
question("How many orders are there for three threads of two steps?",
         count([[a, b], [c, d], [e, f]], N), first(N, 90)).
question("Which steps can come first?", next_step([[a, b], [], [c]], Step, Rest),
         set(Step-Rest, [a-[[b], [], [c]], c-[[a, b], [], []]])).
question("What if Bob starts after Ann is done?",
         balance([read(ann), write(ann, 10), read(bob), write(bob, 5)], 100, End), set(End, [115])).
question("Which balances are possible for 100 + 10 + 5?",
         ( deposits(Ts), every_order(Ts, O), balance(O, 100, End) ), set(End, [105, 110, 115])).
question("How many orders lose money?",
         ( deposits(Ts), findall(O, loses_money(Ts, 100, O), Os), length(Os, N) ), first(N, 4)).
question("Does one person alone lose money?", loses_money([[read(ann), write(ann, 10)]], 100, _),
         no).
question("Could this log of 24 steps have happened?",
         ( long_threads(Ts), long_log(Log), every_order(Ts, Log) ), work(100000, yes)).
question("Could b have come before a, if a thread does a and then b?",
         every_order([[a, b], [c]], [b|_]), no).
