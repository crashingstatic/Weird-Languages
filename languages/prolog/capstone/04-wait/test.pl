:- use_module(exercise(capstone/4)).

% To keep the questions short: these are the messages that Eve has in some of them.
two_boxes([enc(n('Na', 1), k(alice, bob)), enc(n('Nb', 2), k(alice, bob))]).

message_2(enc(pair(n('Na', 1), n('Nb', 2)), pk(alice))).

% A message with 12 holes
long(pair(A, pair(B, pair(C, pair(D, pair(E, pair(F, enc(pair(G, pair(H, pair(I, pair(J, K)))), L)))))))).

question("Can she make something that she has?", possible([make(n('Na', 1), [n('Na', 1)])], W),
         bag(W, [[]])).
question("And a secret that she doesn't have?", possible([make(n('Nb', 2), [n('Na', 1)])], W), no).
question("What can be in a hole that nobody has looked at?", possible([make(X, [n('Na', 1)])], W),
         bag(X/W, [Y/[make(Y, [n('Na', 1)])]])).
question("In how many ways can she make a pair of two holes?",
         possible([make(pair(X, Y), [n('Na', 1), n('Nb', 2)])], _), bag(pair(X, Y), [pair(_, _)])).
question("What fits into a box that only Alice and Bob can lock?",
         ( two_boxes(Pieces), possible([make(enc(X, k(alice, bob)), Pieces)], W) ),
         bag(X/W, [n('Na', 1)/[], n('Nb', 2)/[]])).
question("What if Bob's box has to have Na in it, which Eve doesn't know?",
         ( message_2(M), possible([make(enc(pair(n('Na', 1), X), pk(alice)), [M])], W) ),
         bag(X/W, [n('Nb', 2)/[]])).
question("And if she does?",
         ( message_2(M), possible([make(enc(pair(n('Na', 1), X), pk(alice)), [n('Na', 1), M])], _) ),
         bag(X, [n('Nb', 2), _])).
question("What if one hole is in two messages, and she had less when she made the first one?",
         ( two_boxes([Box|_]), possible([make(enc(X, k(alice, bob)), [Box]), make(X, [])], _) ), no).
question("And the other way around?",
         ( two_boxes([Box|_]), possible([make(X, []), make(enc(X, k(alice, bob)), [Box])], _) ), no).
question("And if she had enough?",
         ( two_boxes([Box|_]),
           possible([make(X, [n('Na', 1)]), make(enc(X, k(alice, bob)), [Box])], W) ),
         bag(X/W, [n('Na', 1)/[]])).
question("What can she always make?",
         ( member(M, [alice, server, pk(bob), time(_), k(eve, server), k(bob, eve), k(alice, bob)]),
           possible([make(M, [])], _) ),
         set(M, [alice, server, pk(bob), time(_), k(eve, server), k(bob, eve)])).
question("Whose key can this be, if she has none?", possible([make(k(Who, server), [])], _),
         bag(Who, [eve])).
question("Can a message be a part of itself?",
         possible([make(enc(X, k(alice, bob)), [enc(pair(X, alice), k(alice, bob))])], _), no).
question("How many ways are there to make a message with 12 holes?",
         ( long(M), possible([make(M, [n('Na', 1), n('Nb', 2)])], W), length(W, Holes) ),
         work(100000, bag(Holes, [12]))).
