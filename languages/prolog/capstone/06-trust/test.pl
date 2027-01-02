:- use_module(exercise(capstone/6)).
:- use_module(exercise(capstone/5)).
:- use_module(exercise(capstone/examples)).

accepted([], []).
accepted([event(Run, _, recv(_))|Trace], [Run|Runs]) :- accepted(Trace, Runs).
accepted([event(_, _, send(_))|Trace], Runs) :- accepted(Trace, Runs).

attack(Example, Claim, Runs) :-
    example(Example, Protocol), play(Protocol, Play), fooled(Claim, Play),
    Play = play(_, Trace, _, _), accepted(Trace, Runs).

% play(+Partner, ?AlicesNa, ?BobsNa, +Left, -Play): Alice calls Partner. Left is what isn't done yet.
play(Partner, AlicesNa, BobsNa, Left,
     play([role(1, 'A', ['Na'=AlicesNa, 'A'=alice, 'B'=Partner, 'S'=server], []),
           role(2, 'B', ['Na'=BobsNa, 'A'=alice, 'B'=bob, 'S'=server], [])], [], Left, [])).

question("Is Bob fooled if both agree?",
         ( play(bob, n('Na', 1), n('Na', 1), [], Play), fooled(trusts('B', 'A', 'Na'), Play) ), no).
question("What if Alice has another Na?",
         ( play(bob, n('Na', 1), n('Na', 7), [], Play), fooled(trusts('B', 'A', 'Na'), Play) ), yes).
question("What if Bob's Na could be anything?",
         ( play(bob, n('Na', 1), Na, [], Play), fooled(trusts('B', 'A', 'Na'), Play) ),
         bag(Na, [_])).
question("What if Alice was talking to Eve?",
         ( play(eve, n('Na', 1), n('Na', 1), [], Play), fooled(trusts('B', 'A', 'Na'), Play) ), yes).
question("If Alice calls Eve, can she be fooled about Bob?",
         ( play(eve, n('Na', 1), n('Na', 1), [], Play), fooled(trusts('A', 'B', 'Na'), Play) ), no).
question("Does it count before Bob is done?",
         ( play(eve, n('Na', 1), n('Na', 1), [[], [event(2, _, recv(alice))]], Play),
           fooled(trusts('B', 'A', 'Na'), Play) ),
         no).
question("Does Alice have to be done?",
         ( play(bob, n('Na', 1), n('Na', 1), [[event(1, _, recv(bob))], []], Play),
           fooled(trusts('B', 'A', 'Na'), Play) ),
         no).
question("How is Bob fooled in ns.txt?", attack(ns, trusts('B', 'A', 'Nb'), Runs),
         first(Runs, [2, 1, 2])).
question("And Alice?", attack(ns, trusts('A', 'B', 'Na'), _), no).
question("And Bob in nsl.txt?", attack(nsl, trusts('B', 'A', 'Nb'), _), no).
question("And in loose.txt?", attack(loose, trusts('B', 'A', 'Na'), Runs), first(Runs, [2])).
question("And in relay.txt?", attack(relay, trusts('B', 'A', 'Kab'), _), no).
