:- use_module(exercise(04/09)).

swap([regs(5, 9)-regs(9, 5), regs(2, 7)-regs(7, 2)]).

best(Names, Examples, Length) :- once(shortest_program(Names, Examples, P)), length(P, Length).

question("What do two instructions do to 5 and 9?", run([add(a, b), sub(b, a)], regs(5, 9), Regs),
         set(Regs, [regs(14, -5)])).
question("What does the empty program do?", run([], regs(5, 9), Regs), set(Regs, [regs(5, 9)])).
question("Which instructions turn 4 and 1 into 0 and 1?", run([I], regs(4, 1), regs(0, 1)),
         set(I, [xor(a, a), sub(a, a)])).
question("How do you swap with xor?", ( swap(Es), shortest_program([xor], Es, P) ),
         take(2, P, [[xor(a, b), xor(b, a), xor(a, b)], [xor(b, a), xor(a, b), xor(b, a)]])).
question("How do you set a to zero with xor?",
         shortest_program([xor], [regs(5, 9)-regs(0, 9), regs(2, 7)-regs(0, 7)], P),
         first(P, [xor(a, a)])).
question("How many instructions does a swap take with add, sub and neg?",
         ( swap(Es), best([add, sub, neg], Es, N) ), first(N, 4)).
question("How do you multiply a by 8 with add?",
         shortest_program([add], [regs(3, 5)-regs(24, 5), regs(1, 4)-regs(8, 4)], P),
         first(P, [add(a, a), add(a, a), add(a, a)])).
question("What if the first example is a coincidence? 2 + 2 is also 2 * 2.",
         shortest_program([add], [regs(2, 2)-regs(4, 2), regs(3, 5)-regs(8, 5)], P),
         first(P, [add(a, b)])).
question("How many instructions does a = a - 2b take with sub?",
         best([sub], [regs(3, 5)-regs(-7, 5), regs(1, 4)-regs(-7, 4)], N), first(N, 2)).
