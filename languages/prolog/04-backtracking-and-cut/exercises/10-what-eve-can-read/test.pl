:- use_module(exercise(04/10)).

% Alice starts a run with Eve, and sends her number. Bob has sent his number to Alice.
heard([enc(pair(n(na, 1), alice), pk(eve)), enc(pair(n(na, 2), n(nb, 2)), pk(alice))]).

% The plan is locked with a session key, which is locked with an old key. The old key leaks at the
% end.
late_key([enc(n(plan, 1), k(session)), enc(k(session), k(old)), k(old)]).

question("What can Eve read if Alice calls her?", ( heard(Ms), readable(Ms, M) ),
         set(M,
             [enc(pair(n(na, 1), alice), pk(eve)), pair(n(na, 1), alice), n(na, 1), alice,
              enc(pair(n(na, 2), n(nb, 2)), pk(alice))])).
question("Can she read what Bob sent to Alice?", ( heard(Ms), readable(Ms, n(nb, 2)) ), no).
question("Can she call Bob, and say that she's Alice?",
         ( heard(Ms), can_make(Ms, enc(pair(n(na, 1), alice), pk(bob))) ), yes).
question("Can she make a message with a number that she doesn't know?",
         ( heard(Ms), can_make(Ms, enc(n(nb, 2), pk(bob))) ), no).
question("Can she send on a box that she can't open?",
         ( heard(Ms), can_make(Ms, pair(eve, enc(pair(n(na, 2), n(nb, 2)), pk(alice)))) ), yes).
question("Can she read a message if its key comes before it?",
         readable([k(old), enc(n(plan, 1), k(old))], n(plan, 1)), yes).
question("Can she read a message if its key comes much later?",
         ( late_key(Ms), readable(Ms, n(plan, 1)) ), yes).
question("Can she open a box if she has to put the key together?",
         readable([enc(n(plan, 1), pair(n(na, 1), n(nb, 1))), n(nb, 1), n(na, 1)], n(plan, 1)),
         yes).
question("Can she open two boxes that hold each other's keys?",
         ( member(M, [k(one), k(two)]), can_make([enc(k(one), k(two)), enc(k(two), k(one))], M) ),
         no).
