:- use_module(exercise(08/10)).
:- use_module(programs).
:- use_module(exercise(04/10)).

names([alice, bob, eve]).

% Alice asks in one conversation, and answers in another.
both_roles(Login, [Asks, Answers]) :-
    asks(Login, n(na, 1), bob, Asks), answers(Login, bob, Answers).

question("What can Eve build from a and b with size 1?", buildable([a, b], 1, M), set(M, [a, b])).
question("And with size 3?", buildable([a, b], 3, M),
         set(M,
             [a, b, pair(a, a), pair(a, b), pair(b, a), pair(b, b), enc(a, a), enc(a, b), enc(b, a),
              enc(b, b)])).
question("Does she read what she can open?",
         ( buildable([enc(n(na, 1), k(x)), k(x)], 1, M), M = n(_, _) ), set(M, [n(na, 1)])).
question("Can she build something with size 5 that she shouldn't?",
         ( Heard = [a, enc(n(na, 1), k(x)), pair(b, n(nb, 1))], buildable(Heard, 5, M),
           \+ can_make(Heard, M) ),
         no).
question("Can Eve break in if Alice only asks?",
         ( names(Heard), asks(simple, n(na, 1), bob, Asks), break_in([Asks], Heard, 5, _) ), no).
question("What if Alice uses the number from yesterday again?",
         ( names(Names), asks(simple, n(na, 0), bob, Asks), Old = enc(n(na, 0), k(alice, bob)),
           break_in([Asks], [Old|Names], 3, T) ),
         set(T, [[send(pair(alice, n(na, 0))), recv(enc(n(na, 0), k(alice, bob)))]])).
question("How does Eve break in if Alice asks and answers?",
         ( names(Heard), both_roles(simple, Runs), break_in(Runs, Heard, 3, T) ),
         set(T,
             [[send(pair(alice, n(na, 1))), recv(pair(bob, n(na, 1))),
               send(enc(n(na, 1), k(alice, bob))), recv(enc(n(na, 1), k(alice, bob)))]])).
question("Does it help if the box says who locked it?",
         ( names(Heard), both_roles(named, Runs), break_in(Runs, Heard, 5, _) ), no).
