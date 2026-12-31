:- use_module(exercise(capstone/5)).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/examples)).

% attack(+Protocol, +Claim, -Trace, -Runs): Runs has the run of each accepted message, in order.
attack(Protocol, Claim, Trace, Runs) :-
    play(Protocol, Play), learned(Claim, Play), Play = play(_, Trace, _, _), accepted(Trace, Runs).

accepted([], []).
accepted([event(Run, _, recv(_))|Trace], [Run|Runs]) :- accepted(Trace, Runs).
accepted([event(_, _, send(_))|Trace], Runs) :- accepted(Trace, Runs).

how_many(Protocol, N) :- play(Protocol, play(_, Trace, _, _)), accepted(Trace, Runs), length(Runs, N).

% Who can be the first to accept something?
starts(Protocol, Run) :-
    play(Protocol, play(_, Trace, _, _)), accepted(Trace, Runs),
    ( Runs = [_, _|_] -> !, fail ; Runs = [Run] ).

% Bob gets a key, and proves that he has it.
new_key(protocol([msg('A', 'B', enc('Kab', pk('B'))), msg('B', 'A', enc('A', 'Kab')),
                  msg('A', 'B', enc('B', 'Kab'))], [], [])).

% The server opens Bob's box, and passes on what's inside to whoever asks.
helpful(protocol([msg('B', 'S', enc('Nb', k('B', 'S'))), msg('A', 'S', 'A'),
                  msg('S', 'A', enc('Nb', k('A', 'S')))], [], [])).

% Bob gets a number without a box, and then again in a box from Alice.
twice(protocol([msg('S', 'B', 'Na'), msg('A', 'B', enc('Na', k('A', 'B')))], [], [])).

one_step(protocol([msg('A', 'B', enc('Na', pk('B')))], [], [])).

question("What happens before anyone accepts anything in ns.txt?",
         ( example(ns, Protocol), play(Protocol, play(_, Trace, _, _)) ),
         first(Trace, [event(1, T, send(enc(pair(n('Na', 1), alice), pk(bob))))])).
question("And in ns-shared.txt, where a message has leaked?",
         ( example('ns-shared', Protocol), play(Protocol, play(_, Trace, _, _)) ),
         first(Trace,
               [event(old, T0, send(pair(n('Kab', old), enc(pair(n('Kab', old), alice), k(bob, server))))),
                event(1, T1, send(pair(alice, pair(bob, n('Na', 1)))))])).
question("Are plays with fewer accepted messages first?",
         ( example(ns, Protocol), findall(N, how_many(Protocol, N), Ns), append(_, [N1, N2|_], Ns), N1 > N2 ),
         no).
question("How does Eve learn Nb in ns.txt?",
         ( example(ns, Protocol), attack(Protocol, secret('Nb', 'B'), Trace, _) ),
         first(Trace,
               [event(1, T1, send(enc(pair(n('Na', 1), alice), pk(eve)))),
                event(2, T2, recv(enc(pair(n('Na', 1), alice), pk(bob)))),
                event(2, T2, send(enc(pair(n('Na', 1), n('Nb', 2)), pk(alice)))),
                event(1, T3, recv(enc(pair(n('Na', 1), n('Nb', 2)), pk(alice)))),
                event(1, T3, send(enc(n('Nb', 2), pk(eve))))])).
question("Does Lowe's version in nsl.txt keep it secret?",
         ( example(nsl, Protocol), attack(Protocol, secret('Nb', 'B'), _, _) ), no).
question("Who accepts something in the attack on otway-rees.txt?",
         ( example('otway-rees', Protocol), attack(Protocol, secret('Text', 'A'), _, Runs) ),
         first(Runs, [1])).
question("And in the one on ns-shared.txt?",
         ( example('ns-shared', Protocol), attack(Protocol, secret('Kab', 'B'), _, Runs) ),
         first(Runs, [2, 2])).
question("When does it count that Eve knows a key that Bob was sent?",
         ( new_key(Protocol), attack(Protocol, secret('Kab', 'B'), _, Runs) ), first(Runs, [2, 2])).
question("Eve needs a number that she only has in a box. Can Bob finish?",
         ( twice(Protocol), play(Protocol, Play), Play = play([_, Bob|_], _, _, _), finished(Bob, Play) ),
         no).
question("Is it a problem if Alice tells Eve a secret herself?",
         ( one_step(Protocol), attack(Protocol, secret('Na', 'A'), _, _) ), no).
question("What if Eve asks a server under her own name?",
         ( helpful(Protocol), attack(Protocol, secret('Nb', 'B'), _, Runs) ), first(Runs, [3, 3])).
question("There are three servers in frog.txt. Which one starts?",
         ( example(frog, Protocol), starts(Protocol, Run) ), set(Run, [3])).
