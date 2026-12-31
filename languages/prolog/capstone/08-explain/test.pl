:- use_module(exercise(capstone/8)).
:- use_module(exercise(capstone/7)).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/examples)).

found(Example, Claim, Play) :- example(Example, Protocol), once(attack(Protocol, Claim, Play)).

accepted(play(_, Trace, _, _), N) :-
    findall(Run, member(event(Run, _, recv(_)), Trace), Runs), length(Runs, N).

% play(+Trace, -Play): a play in which Bob has made the secret Nb
play(Trace, play([role(2, 'B', ['Nb'=n('Nb', 2), 'A'=alice, 'B'=bob, 'S'=server], [])], Trace, [], [])).

% Small steps, to build protocols from
item(1, msg('A', 'B', enc('Na', pk('B')))).
item(2, msg('B', 'A', enc('Nb', pk('A')))).
item(3, msg('A', 'B', enc('Nb', pk('B')))).
item(4, msg('B', 'A', enc('Nb', 'Na'))).

items(Items) :- findall(Item, item(_, Item), Items).
steps(Numbers, Steps) :- findall(Item, ( member(N, Numbers), item(N, Item) ), Steps).

% Tools with a mistake. Each is used like attack/3.
finds_nothing(_, _, _) :- fail.
always_worried(Protocol, _, Play) :- once(play_of(Protocol, Play)).
only_short(Protocol, Claim, Play) :- once(attack(Protocol, Claim, Play)), accepted(Play, N), N =< 1.
honest_alice(Protocol, Claim, Play) :-
    attack(Protocol, Claim, Play), Play = play([Alice|_], _, _, _), honest(Alice).

play_of(protocol(Steps, _, _), play(Roles, [], [], [])) :- cast(Steps, [], Roles).

question("What does Eve use for each message in the attack on ns.txt?",
         ( found(ns, trusts('B', 'A', 'Nb'), Play), explain(Play, N, Sources) ),
         bag(N-Sources,
             [2-[n('Na', 1)-1], 4-[enc(pair(n('Na', 1), n('Nb', 2)), pk(alice))-3], 6-[n('Nb', 2)-5]])).
question("And on ns-shared.txt, where a message has leaked?",
         ( found('ns-shared', secret('Kab', 'B'), Play), explain(Play, N, Sources), msort(Sources, Sorted) ),
         bag(N-Sorted,
             [3-[enc(pair(n('Kab', old), alice), k(bob, server))-1], 5-[n('Kab', old)-1, n('Nb', 2)-4]])).
question("What if she can make the whole message up?",
         ( play([event(2, 0, recv(pair(alice, X)))], Play), explain(Play, 1, Sources) ), bag(Sources, [[]])).
question("Is this one real?",
         ( play([event(1, 0, send(enc(n('Nb', 2), pk(eve)))), event(2, 0, recv(n('Nb', 2)))], Play),
           real(secret('Nb', 'B'), Play) ),
         yes).
question("And if Eve hears it too late?",
         ( play([event(2, 0, recv(n('Nb', 2))), event(1, 0, send(enc(n('Nb', 2), pk(eve))))], Play),
           real(secret('Nb', 'B'), Play) ),
         no).
question("And if she never learns the secret?",
         ( play([event(2, 0, send(enc(n('Nb', 2), pk(alice)))), event(2, 0, recv(X))], Play),
           real(secret('Nb', 'B'), Play) ),
         no).
question("Is the attack on frog.txt real?",
         ( Claim = recent('Kab', 'B', 10), found(frog, Claim, Play), real(Claim, Play) ), yes).
question("Is the first one on false-alarm.txt?",
         ( Claim = trusts('A', 'B', 'Na'), found('false-alarm', Claim, Play), real(Claim, Play) ), no).
question("How many messages are accepted in the first one there that's real?",
         ( Claim = trusts('A', 'B', 'Na'), example('false-alarm', Protocol),
           attack(Protocol, Claim, Play), real(Claim, Play), accepted(Play, N) ),
         first(N, 4)).
question("Which of these does the slow attacker break?",
         ( member(Numbers, [[2], [4], [1, 4], [1, 2], [1, 2, 3]]), steps(Numbers, Steps),
           slowly(secret('Nb', 'B'), Steps) ),
         bag(Numbers, [[1, 4], [1, 2, 3]])).
question("Does it wait until Bob is done, for a key that he was sent?",
         ( member(Steps, [[msg('A', 'B', enc('Kab', pk('B')))],
                          [msg('A', 'B', enc('Kab', pk('B'))), msg('B', 'A', 'A'),
                           msg('A', 'B', enc('Kab', k('A', 'B')))]]),
           slowly(secret('Kab', 'B'), Steps), length(Steps, N) ),
         bag(N, [1])).
question("Is there a small protocol that your tool gets wrong?",
         ( items(Items), disagreement(attack, secret('Nb', 'B'), Items, _) ), no).
question("And one that finds nothing?",
         ( items(Items), disagreement(finds_nothing, secret('Nb', 'B'), Items, Steps) ),
         first(Steps, [msg('A', 'B', enc('Nb', pk('B')))])).
question("And one that's always worried?",
         ( items(Items), disagreement(always_worried, secret('Nb', 'B'), Items, Steps) ), first(Steps, [])).
question("And one that gives up after one accepted message?",
         ( items(Items), disagreement(only_short, secret('Nb', 'B'), Items, Steps), length(Steps, N) ),
         first(N, 2)).
question("And one in which Alice never calls Eve?",
         ( items(Items), disagreement(honest_alice, secret('Nb', 'B'), Items, Steps), length(Steps, N) ),
         first(N, 2)).
