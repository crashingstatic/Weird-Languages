:- use_module(exercise(02/09)).

question("What does Alice send first?", alice(alice, bob, na, [send(M)|_]),
         first(M, enc(pair(na, alice), pk(bob)))).
question("What does Bob reply to that?",
         ( bob(bob, nb, Steps), reply(Steps, enc(pair(na, alice), pk(bob)), Reply) ),
         first(Reply, enc(pair(na, nb), pk(alice)))).
question("And what does Alice answer?",
         ( alice(alice, bob, na, [_|Steps]), reply(Steps, enc(pair(na, nb), pk(alice)), Reply) ),
         first(Reply, enc(nb, pk(bob)))).
question("Does Bob open a box that's locked for Carol?",
         ( bob(bob, nb, Steps), accepts(Steps, enc(pair(na, alice), pk(carol))) ), no).
question("Does Alice take a reply with the wrong number?",
         ( alice(alice, bob, na, [_|Steps]), accepts(Steps, enc(pair(n7, nb), pk(alice))) ), no).
question("What does Bob reply to Carol?",
         ( bob(bob, nb, Steps), reply(Steps, enc(pair(n5, carol), pk(bob)), Reply) ),
         first(Reply, enc(pair(n5, nb), pk(carol)))).
question("What would Bob accept as his first message?",
         ( bob(bob, nb, Steps), accepts(Steps, Message) ),
         first(Message, enc(pair(_, _), pk(bob)))).
question("What would Alice accept in step 2?",
         ( alice(alice, bob, na, [_|Steps]), accepts(Steps, Message) ),
         first(Message, enc(pair(na, _), pk(alice)))).
question("Would Bob accept a whole box as somebody's number?",
         ( bob(bob, nb, Steps), accepts(Steps, enc(pair(enc(x, pk(eve)), alice), pk(bob))) ), yes).
