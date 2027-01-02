:- use_module(exercise(02/10)).

template(script(Run, [recv(hello(Partner)), send(challenge(n(nb, Run), Partner))])).

question("What are the steps of run 7?", ( template(T), new_run(T, 7, Steps) ),
         first(Steps, [recv(hello(P)), send(challenge(n(nb, 7), P))])).
question("Is the template unchanged after a run?",
         ( template(T), new_run(T, 7, [recv(hello(alice))|_]) ),
         first(T, script(R, [recv(hello(P)), send(challenge(n(nb, R), P))]))).
question("Can two runs talk to different people?",
         ( template(T), new_runs(T, runs([recv(hello(alice)), A], [recv(hello(carol)), B])) ),
         first(A/B, send(challenge(n(nb, 1), alice))/send(challenge(n(nb, 2), carol)))).
question("Do two runs have different secrets?",
         ( template(T),
           new_runs(T, runs([_, send(challenge(N1, _))], [_, send(challenge(N2, _))])) ),
         first(N1/N2, n(nb, 1)/n(nb, 2))).
question("What does Alice send in run 3?", alice_run(3, bob, [send(M)|_]),
         first(M, enc(pair(n(na, 3), alice), pk(bob)))).
question("What does Bob wait for at the end of run 4?", bob_run(4, [_, _, recv(M)]),
         first(M, enc(n(nb, 4), pk(bob)))).
question("If run 1 finds out who a shared partner is, does run 2 know?",
         ( template(T), T = script(_, [recv(hello(P))|_]),
           new_runs_with(T, P, runs(Steps1, Steps2)),
           Steps1 = [recv(hello(alice))|_], Steps2 = [recv(hello(X))|_] ),
         first(X, alice)).
question("Do two runs with a shared partner have different secrets?",
         ( template(T), T = script(_, [recv(hello(P))|_]),
           new_runs_with(T, P, runs([_, send(challenge(N1, _))], [_, send(challenge(N2, _))])) ),
         first(N1/N2, n(nb, 1)/n(nb, 2))).
