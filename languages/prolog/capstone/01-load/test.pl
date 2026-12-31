:- use_module(exercise(capstone/1)).
:- use_module(library(readutil), [read_file_to_codes/3]).

:- prolog_load_context(directory, Here), assertz(here(Here)).
:- dynamic here/1.

file(Name, Text) :-
    here(Here), atomic_list_concat([Here, '/../protocols/', Name, '.txt'], File),
    read_file_to_codes(File, Text, []).

text(bad_message, `A -> B: Na\nwindow 5\nB -> A: {Na\nsecret Na of B`).
text(bad_setting, `A -> B: Na\nservers three\nsecret Na of B`).
text(unknown_name, `A -> B: Na\nsecret Nb of B`).
text(unknown_player, `A -> B: Na\nsecret Na of C`).
text(no_part, `A -> B: Na\nsecret Na of S`).
text(not_seen, `A -> S: Na\nS -> B: Nb\nsecret Na of B`).
text(strange_step, `A -> C: Na\nsecret Na of A`).
text(strange_key, `A -> B: {Na}k(A,C)\nsecret Na of A`).
text(trusts_nobody, `A -> B: Na\nB trusts S on Na`).
text(leak, `A -> B: Na\nleaked {Na, Kab}k(A,B)\nsecret Na of A`).
text(no_secret, `A -> B: Na, now\nsecret now of B`).

question("What's in ns.txt?", ( file(ns, T), load(T, R) ),
         bag(R,
             [ok(protocol([msg('A', 'B', enc(pair('Na', 'A'), pk('B'))),
                           msg('B', 'A', enc(pair('Na', 'Nb'), pk('A'))),
                           msg('A', 'B', enc('Nb', pk('B')))],
                          [secret('Nb', 'B'), trusts('B', 'A', 'Nb'), trusts('A', 'B', 'Na')],
                          []))])).
question("Does it read claims about time, and settings?", ( file(frog, T), load(T, R) ),
         bag(R,
             [ok(protocol([msg('A', 'S', pair('A', enc(pair(now, pair('B', 'Kab')), k('A', 'S')))),
                           msg('S', 'B', enc(pair(now, pair('A', 'Kab')), k('B', 'S')))],
                          [recent('Kab', 'B', 10)],
                          [window(5), servers(3)]))])).
question("What has leaked in ns-shared.txt?",
         ( file('ns-shared', T), load(T, ok(protocol(_, _, Settings))) ),
         bag(Settings, [[leaked(pair('Kab', enc(pair('Kab', 'A'), k('B', 'S'))))]])).
question("Which line has a message that isn't closed?", ( text(bad_message, T), load(T, R) ),
         bag(R, [mistake(3)])).
question("Which line has a setting that isn't a number?", ( text(bad_setting, T), load(T, R) ),
         bag(R, [mistake(2)])).
question("What if a claim is about a name that isn't in any message?",
         ( text(unknown_name, T), load(T, R) ), bag(R, [unknown('Nb')])).
question("What if a claim is about a player that doesn't exist?",
         ( text(unknown_player, T), load(T, R) ), bag(R, [unknown('C')])).
question("What if it's about a player that has no part in this?",
         ( text(no_part, T), load(T, R) ), bag(R, [unknown('S')])).
question("What if that player never sends or gets the name?",
         ( text(not_seen, T), load(T, R) ), bag(R, [unknown('Na')])).
question("What if a step has a player that doesn't exist?",
         ( text(strange_step, T), load(T, R) ), bag(R, [unknown('C')])).
question("What if a key has one?", ( text(strange_key, T), load(T, R) ), bag(R, [unknown('C')])).
question("What if someone trusts a player that has no part in this?",
         ( text(trusts_nobody, T), load(T, R) ), bag(R, [unknown('S')])).
question("What if a leaked name isn't in any step?", ( text(leak, T), load(T, R) ),
         bag(R, [unknown('Kab')])).
question("Can the time be a secret?", ( text(no_secret, T), load(T, R) ), bag(R, [unknown(now)])).
