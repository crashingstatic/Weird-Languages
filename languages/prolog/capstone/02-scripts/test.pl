:- use_module(exercise(capstone/2)).
:- use_module(exercise(capstone/examples)).
:- use_module(exercise(02/10), [new_run/3]).

% role(+Steps, +Player, +Run, -Names, -Events): a run in which Alice and Bob talk to each other
role(Steps, Player, Run, Names, Events) :-
    script(Steps, Player, Script), new_run(Script, Run, role(Run, Player, Names, Events)),
    memberchk('A'=alice, Names), memberchk('B'=bob, Names).

does(Example, Player, Run, Events) :-
    example(Example, protocol(Steps, _, _)), role(Steps, Player, Run, _, Events).

knows(Example, Player, Run, Name, Value) :-
    example(Example, protocol(Steps, _, _)), role(Steps, Player, Run, Names, _),
    member(Name=Value, Names).

% Bob gets a box that he can't open, and returns it.
returned([msg('A', 'B', enc('Na', pk('A'))), msg('B', 'A', pair('Na', enc('Na', pk('A'))))]).

question("What does Alice do in ns.txt?", does(ns, 'A', 1, Events),
         bag(Events,
             [[event(1, T1, send(enc(pair(n('Na', 1), alice), pk(bob)))),
               event(1, T2, recv(enc(pair(n('Na', 1), Nb), pk(alice)))),
               event(1, T2, send(enc(Nb, pk(bob))))]])).
question("And Bob?", does(ns, 'B', 2, Events),
         bag(Events,
             [[event(2, T1, recv(enc(pair(Na, alice), pk(bob)))),
               event(2, T1, send(enc(pair(Na, n('Nb', 2)), pk(alice)))),
               event(2, T2, recv(enc(n('Nb', 2), pk(bob))))]])).
question("Can the same script be used for another run?", ( does(ns, 'B', 7, [_, Event|_]) ),
         bag(Event, [event(7, T, send(enc(pair(Na, n('Nb', 7)), pk(alice))))])).
question("What does Alice pass on in ns-shared.txt, without being able to read it?",
         does('ns-shared', 'A', 1, [_, Gets, Sends|_]),
         bag(Gets-Sends,
             [event(1, T, recv(enc(pair(n('Na', 1), pair(bob, pair(Kab, Ticket))), k(alice, server))))
              - event(1, T, send(Ticket))])).
question("And Bob in otway-rees.txt?", does('otway-rees', 'B', 2, [Gets, Sends|_]),
         bag(Gets-Sends,
             [event(2, T, recv(pair(M, pair(alice, pair(bob, Box)))))
              - event(2, T, send(pair(M, pair(alice, pair(bob, pair(Box,
                    enc(pair(n('Nb', 2), pair(M, pair(alice, bob))), k(bob, server)))))))) ])).
question("What if he returns a box, and also something of the same name?",
         ( returned(Steps), role(Steps, 'B', 2, _, Events) ),
         bag(Events, [[event(2, T, recv(Box)), event(2, T, send(pair(n('Na', 2), Box)))]])).
question("What does the server do in ns-shared.txt?", does('ns-shared', 'S', 3, Events),
         bag(Events,
             [[event(3, T, recv(pair(alice, pair(bob, Na)))),
               event(3, T, send(enc(pair(Na, pair(bob, pair(n('Kab', 3),
                   enc(pair(n('Kab', 3), alice), k(bob, server))))), k(alice, server))))]])).
question("Which times does the server see and send in frog.txt?", does(frog, 'S', 3, Events),
         bag(Events,
             [[event(3, T, recv(pair(alice, enc(pair(time(X), pair(bob, Kab)), k(alice, server))))),
               event(3, T, send(enc(pair(time(T), pair(alice, Kab)), k(bob, server))))]])).
question("Does Bob remember which time he saw, and when?",
         ( example(frog, protocol(Steps, _, _)), role(Steps, 'B', 2, Names, [event(_, T, recv(M))]),
           member(now(T0)=Seen, Names) ),
         bag(T0/T/Seen/M, [T1/T1/time(X)/enc(pair(time(X), pair(alice, Kab)), k(bob, server))])).
question("Does Alice's own time go into her notes?", knows(frog, 'A', 1, now(_), _), no).
question("What does Alice know as Na in ns.txt?", knows(ns, 'A', 1, 'Na', Value),
         bag(Value, [n('Na', 1)])).
question("And Bob, before anything has happened?", knows(ns, 'B', 2, 'Na', Value), bag(Value, [Na])).
question("What if someone has no part in it?", does(ns, 'S', 3, Events), bag(Events, [[]])).
