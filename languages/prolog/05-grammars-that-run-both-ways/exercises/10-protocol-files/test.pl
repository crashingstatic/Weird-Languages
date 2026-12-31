:- use_module(exercise(05/10)).

text(right, `# Needham-Schroeder, 1978\n\
A -> B: {Na, A}pk(B)\n\
B -> A: {Na, Nb}pk(A)\n\
\n\
A -> B: {Nb}pk(B)\n\
secret Nb of B\n\
B trusts A on Nb\n`).
text(bad_message, `A -> B: {Na, A}pk(B)\n\
\n\
B -> A: {Na, Nbpk(A)\n\
A -> B: {Nb}pk(B)`).
text(bad_claim, `# two mistakes\n\
A -> B: Na\n\
B -> A: Na\n\
\n\
secret Na B\n\
A trust B on Na`).

question("What's in the file above?", ( text(right, T), protocol(T, R) ),
         bag(R,
             [ok([msg('A', 'B', enc(pair('Na', 'A'), pk('B'))),
                  msg('B', 'A', enc(pair('Na', 'Nb'), pk('A'))),
                  msg('A', 'B', enc('Nb', pk('B')))],
                 [secret('Nb', 'B'), trusts('B', 'A', 'Nb')])])).
question("What's in an empty file?", protocol(``, R), bag(R, [ok([], [])])).
question("What's in a file with only a comment?", protocol(`# nothing yet`, R),
         bag(R, [ok([], [])])).
question("Can a step be the last line, without an end?", protocol(`A -> B: Na`, R),
         bag(R, [ok([msg('A', 'B', 'Na')], [])])).
question("In which line does someone forget to close a box?",
         ( text(bad_message, T), protocol(T, R) ), bag(R, [mistake(3)])).
question("In which line is the first of two mistakes?", ( text(bad_claim, T), protocol(T, R) ),
         bag(R, [mistake(5)])).
