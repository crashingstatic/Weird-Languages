:- use_module(exercise(capstone/3)).

question("What's left of a pair?", pieces([pair(n('Na', 1), alice)], P), bag(P, [[n('Na', 1)]])).
question("Can she open what's meant for her?",
         ( pieces([enc(pair(n('Na', 1), n('M', 1)), pk(eve))], P), msort(P, Sorted) ),
         bag(Sorted, [[n('M', 1), n('Na', 1)]])).
question("And what's meant for Bob?", pieces([enc(n('Na', 1), pk(bob))], P),
         bag(P, [[enc(n('Na', 1), pk(bob))]])).
question("What about a key that she hears later?",
         ( pieces([n('K', 1), enc(n('Na', 1), n('K', 1))], P), msort(P, Sorted) ),
         bag(Sorted, [[n('K', 1), n('Na', 1)]])).
question("What if the key is in a box that another key opens?",
         ( pieces([enc(n('Na', 1), n('K', 1)), enc(n('K', 1), n('L', 1)), pair(bob, n('L', 1))], P),
           msort(P, Sorted) ),
         bag(Sorted, [[n('K', 1), n('L', 1), n('Na', 1)]])).
question("Whose shared keys does she have?",
         ( pieces([enc(n('Na', 1), k(alice, server)), enc(n('Nb', 1), k(eve, server)),
                   enc(n('Nc', 1), k(alice, eve))], P),
           msort(P, Sorted) ),
         bag(Sorted, [[enc(n('Na', 1), k(alice, server)), n('Nb', 1), n('Nc', 1)]])).
question("What if a key has several parts, and she knows them all?",
         ( pieces([enc(n('Text', 1), pair(n('M', 1), pair(alice, bob))), n('M', 1)], P),
           msort(P, Sorted) ),
         bag(Sorted, [[n('M', 1), n('Text', 1)]])).
question("What if the key is still a hole?", pieces([enc(n('Na', 1), Key)], P),
         bag(P/Key, [[n('Na', 1)]/_])).
question("Does she keep a box that she could make herself?",
         pieces([enc(n('Na', 1), pk(bob)), n('Na', 1)], P), bag(P, [[n('Na', 1)]])).
question("And one with only a hole in it?", pieces([enc(X, pk(bob)), X], P), bag(P/X, [[]/_])).
question("What if the key isn't hers?", pieces([enc(X, k(alice, bob))], P),
         bag(P/X, [[enc(Y, k(alice, bob))]/Y])).
question("Does it matter if she hears something twice?",
         pieces([n('Na', 1), pair(alice, n('Na', 1)), n('Na', 1)], P), bag(P, [[n('Na', 1)]])).
question("Are these two boxes the same?",
         ( pieces([enc(X, k(alice, bob)), enc(n('Na', 1), k(alice, bob))], P), length(P, N) ),
         bag(N/X, [2/_])).
question("Can she lock what she knows, for anyone?",
         can_make([n('Na', 1)], enc(pair(n('Na', 1), alice), pk(bob))), yes).
question("Can she use what's inside a box for her?",
         can_make([enc(n('Na', 1), pk(eve))], pair(n('Na', 1), eve)), yes).
question("Can she pass on a box that she can't open?",
         can_make([pair(alice, enc(n('Na', 1), pk(bob)))], enc(n('Na', 1), pk(bob))), yes).
question("Can she make a secret that she hasn't heard?", can_make([n('Na', 1)], n('Nb', 1)), no).
question("Or someone else's key?", can_make([pair(alice, server)], k(alice, server)), no).
question("Can she make her own key, any time, and a hole?",
         can_make([], pair(k(eve, server), pair(time(5), X))), bag(X, [_])).
question("Does she fill in a hole to make something fit?",
         can_make([enc(n('Na', 1), k(alice, bob))], enc(X, k(alice, bob))), no).
question("Or a hole in what she has heard?",
         can_make([enc(X, k(alice, bob))], enc(n('Na', 1), k(alice, bob))), no).
