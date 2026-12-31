% Can tests reject the old way? For each exercise: a Prolog-shaped answer (module new), the
% answer that a C or Java developer would write first (module old), and one test for both.
% ordinary/2 is the control: the question that the old way was written for. It must pass there,
% or being rejected would prove nothing.
:- use_module(library(clpfd)).
:- use_module(library(occurs), [sub_term/2]).
:- discontiguous exercise/2.
budget(N, G) :- call_with_inference_limit(G, N, R), R \== inference_limit_exceeded.
all(X, G, Want) :- findall(X, G, Xs), msort(Xs, S), msort(Want, S).

% 01/05 people who share a birthday
born(ann, may1). born(bob, may1). born(cat, june2).
new:shared(X, Y) :- dif(X, Y), born(X, D), born(Y, D).
old:shared(X, Y) :- X \= Y, born(X, D), born(Y, D).
exercise('01/05 shared-birthdays', M) :- all(X-Y, M:shared(X,Y), [ann-bob,bob-ann]).

% 02/04 a dictionary: ask first, learn the value later
new:look(K, d(K,V,_), V).
new:look(K, d(K1,_,Rest), V) :- dif(K, K1), new:look(K, Rest, V).
old:look(K, d(K1,V1,Rest), V) :- nonvar(K1), !, ( K == K1 -> V = V1 ; old:look(K, Rest, V) ).
old:look(_, _, missing).
exercise('02/04 self-filling-dictionary', M) :- M:look(bob, D, Early), M:look(ann, D, 1), M:look(bob, D, 7), !, Early == 7.

% 02/06 a two-bit adder, asked to subtract
new:and(0,0,0). new:and(0,1,0). new:and(1,0,0). new:and(1,1,1).
new:xor(0,0,0). new:xor(0,1,1). new:xor(1,0,1). new:xor(1,1,0).
new:or(0,0,0). new:or(0,1,1). new:or(1,0,1). new:or(1,1,1).
old:and(A,B,C) :- C is A /\ B.
old:xor(A,B,C) :- C is A xor B.
old:or(A,B,C) :- C is A \/ B.
full(M,A,B,C,S,D) :- M:xor(A,B,X), M:xor(X,C,S), M:and(A,B,P), M:and(X,C,Q), M:or(P,Q,D).
exercise('02/06 circuits-backward', M) :- all(B0+K, full(M,1,B0,K,0,1), [0+1,1+0]).

% 02/07 is this message the one I sent?
new:mine(M, Ms) :- member(X, Ms), X == M, !.
old:mine(M, Ms) :- member(M, Ms), !.
exercise('02/07 same-or-could-be', M) :- \+ M:mine(note(_), [note(hi)]), M:mine(note(hi), [note(hi)]).

% 02/10 two runs of one script
script([send(hello(N)), get(reply(N,_))]).
new:two_runs(A, B) :- script(S), copy_term(S, A), copy_term(S, B).
old:two_runs(S, S) :- script(S).
exercise('02/10 fresh-copies', M) :- M:two_runs([send(hello(n1))|_], [send(hello(n2))|_]).

% 03/04 split at a separator, and join
new:fields([F], Sep, F) :- maplist(dif(Sep), F).
new:fields([F|Fs], Sep, L) :- append(F, [Sep|Rest], L), maplist(dif(Sep), F), new:fields(Fs, Sep, Rest).
old:fields(Fs, Sep, L) :- old:split(L, Sep, [], Fs).
old:split([], _, Acc, [F]) :- reverse(Acc, F).
old:split([C|Cs], Sep, Acc, Fs) :- ( C == Sep -> reverse(Acc, F), Fs = [F|Fs1], old:split(Cs, Sep, [], Fs1) ; old:split(Cs, Sep, [C|Acc], Fs) ).
exercise('03/04 split-or-join', M) :- once(M:fields(X, ;, [a,b,;,c])), X == [[a,b],[c]], once(M:fields([[a,b],[c]], ;, Y)), Y == [a,b,;,c].

% 03/06 labels before they exist
new:assemble(Prog, Code) :- same_length(Prog, Code), same_length(Prog, Ls), new:lines(Prog, Ls, Ls, Code).
new:lines([], [], _, []).
new:lines([L-I|Is], [L|Ls], All, [C|Cs]) :- new:code(I, All, C), new:lines(Is, Ls, All, Cs).
new:code(nop, _, nop).
new:code(jump(L), All, jump(A)) :- nth0(A, All, L), L \== none.
old:assemble(Prog, Code) :- old:table(Prog, 0, T), old:emit(Prog, T, Code).
old:table([], _, []).
old:table([L-_|Is], N, T) :- ( L == none -> T = T1 ; T = [L-N|T1] ), N1 is N+1, old:table(Is, N1, T1).
old:emit([], _, []).
old:emit([_-nop|Is], T, [nop|Cs]) :- old:emit(Is, T, Cs).
old:emit([_-jump(L)|Is], T, [jump(A)|Cs]) :- memberchk(L-A, T), old:emit(Is, T, Cs).
exercise('03/06 labels-before-they-exist', M) :-
    once(M:assemble([none-jump(end),none-nop,end-nop], C)), C == [jump(2),nop,nop],
    once(M:assemble([_-jump(X),_,Y-nop], [jump(2),nop,nop])), X == Y,
    all(P, M:assemble(P, [jump(9),nop]), []).                    % "no", not an endless search

% 03/07 add at the end, 2000 times
new:fill(N, L) :- new:fill_(N, L).
new:fill_(0, []) :- !.
new:fill_(N, Hole) :- Hole = [N|Hole1], N1 is N-1, new:fill_(N1, Hole1).
old:fill(N, L) :- old:fill(N, [], L).
old:fill(0, L, L) :- !.
old:fill(N, L0, L) :- append(L0, [N], L1), N1 is N-1, old:fill(N1, L1, L).
exercise('03/07 lists-with-a-hole', M) :- budget(50000, M:fill(2000, L)), ground(L), length(L, 2000), L = [2000,1999|_].

% 03/08 groups
new:groups([], []).
new:groups([X|Xs], [[X|G]|Gs]) :- new:same(X, Xs, G, Rest), new:groups_after(X, Rest, Gs).
new:same(_, Rest, [], Rest).
new:same(X, [X|Xs], [X|G], Rest) :- new:same(X, Xs, G, Rest).
new:groups_after(_, [], []).
new:groups_after(X, [Y|Ys], Gs) :- dif(X, Y), new:groups([Y|Ys], Gs).
old:groups([], []).
old:groups([X|Xs], Gs) :- old:walk(Xs, X, [X], Gs).
old:walk([], _, G, [G]).
old:walk([Y|Ys], X, G, Gs) :- ( Y == X -> old:walk(Ys, X, [Y|G], Gs) ; Gs = [G|Gs1], old:walk(Ys, Y, [Y], Gs1) ).
exercise('03/08 groups', M) :- once(M:groups([a,a,b], G)), G == [[a,a],[b]], once(M:groups(L, [[a,a],[b]])), L == [a,a,b], \+ M:groups(_, [[a],[a]]).

% 03/09 five houses: a small version with four facts each
clue(1, S) :- S = [h(_,norwegian,_)|_].
clue(2, S) :- member(h(red,english,_), S).
clue(3, S) :- append(_, [h(green,_,_),h(white,_,_)|_], S).
clue(4, S) :- member(h(green,_,coffee), S).
clue(5, S) :- S = [_,_,h(_,_,milk),_,_].
clue(6, S) :- member(h(yellow,norwegian,_), S).
clue(7, S) :- append(_, [h(_,norwegian,_),h(blue,_,_)|_], S).
clue(8, S) :- member(h(_,ukrainian,tea), S).
clue(9, S) :- member(h(_,spanish,juice), S).
clue(10, S) :- member(h(_,japanese,_), S), member(h(_,_,water), S).
house(C, P, D, h(C,P,D)).
new:street(S) :- length(S, 5), new:clues(1, S).
new:clues(11, _) :- !.
new:clues(N, S) :- clue(N, S), N1 is N+1, new:clues(N1, S).
old:street(S) :- permutation([red,green,white,yellow,blue], Cs), permutation([norwegian,english,ukrainian,spanish,japanese], Ps),
    permutation([coffee,milk,tea,juice,water], Ds), maplist(house, Cs, Ps, Ds, S), new:clues(1, S).
exercise('03/09 street-of-holes', M) :- budget(100000, once(M:street(S))), S = [H|_], H == h(yellow,norwegian,water).

% 04/04 sort by definition, 12 items
new:sorted(L, [X|S]) :- select(X, L, R), new:rest(R, X, S).
new:rest([], _, []).
new:rest(L, X, [Y|S]) :- select(Y, L, R), X =< Y, new:rest(R, Y, S).
old:sorted(L, S) :- permutation(L, S), old:in_order(S).
old:in_order([_]).
old:in_order([X,Y|T]) :- X =< Y, old:in_order([Y|T]).
exercise('04/04 test-early', M) :- budget(500000, once(M:sorted([7,3,12,1,9,5,11,2,10,4,8,6], S))), numlist(1, 12, Want), S == Want.

% 04/05 pets that nobody owns
pet(rex). pet(tom). owns(ann, rex).
new:stray(P) :- pet(P), \+ owns(_, P).
old:stray(P) :- \+ owns(_, P), pet(P).
exercise('04/05 not-proven', M) :- all(P, M:stray(P), [tom]).

% 04/06 cases written like else-if
new:grade(S, high) :- S >= 90.
new:grade(S, mid) :- S >= 50, S < 90.
new:grade(S, low) :- S < 50.
old:grade(S, high) :- S >= 90.
old:grade(S, mid) :- S >= 50.
old:grade(_, low).
exercise('04/06 cut-the-rest', M) :- all(G, M:grade(95,G), [high]), \+ M:grade(95, low).

% 04/08 shortest way through a maze with a loop
door(a,b). door(b,c). door(c,a). door(c,d). door(a,d).
new:route(X, Y, P) :- length(P, _), new:walk(X, Y, P).
new:walk(X, X, [X]).
new:walk(X, Y, [X|P]) :- door(X, Z), new:walk(Z, Y, P).
old:route(X, X, [X]).
old:route(X, Y, [X|P]) :- door(X, Z), old:route(Z, Y, P).
exercise('04/08 shortest-first', M) :- budget(100000, once(M:route(a, d, P))), P == [a,d].

% 05/04 finish my sentence
new:next_word(T, W) :- append(T, [W|_], L), phrase(command, L).
command --> [copy], file, [to], file.
command --> [show], file.
file --> [notes] ; [photo].
old:next_word(T, W) :- phrase(command, T), W = done.
exercise('05/04 finish-my-sentence', M) :- findall(W, M:next_word([copy,notes], W), Ws), sort(Ws, [to]).

% 06/06 20 queens
new:queens(N, Qs) :- length(Qs, N), Qs ins 1..N, new:safe(Qs), labeling([ff], Qs).
new:safe([]).
new:safe([Q|Qs]) :- new:no_attack(Q, Qs, 1), new:safe(Qs).
new:no_attack(_, [], _).
new:no_attack(Q, [R|Rs], D) :- Q #\= R, abs(Q-R) #\= D, D1 is D+1, new:no_attack(Q, Rs, D1).
old:queens(N, Qs) :- numlist(1, N, Ns), old:place(Ns, [], Qs).
old:place([], Qs, Qs).
old:place(Ns, Done, Qs) :- select(Q, Ns, Rest), old:ok(Q, Done, 1), old:place(Rest, [Q|Done], Qs).
old:ok(_, [], _).
old:ok(Q, [R|Rs], D) :- abs(Q-R) =\= D, D1 is D+1, old:ok(Q, Rs, D1).
exercise('06/06 choose-well', M) :- budget(5000000, once(M:queens(24, Qs))), length(Qs, 24).

% 06/07 make a serial number: 10 digits, two checks
new:key(Ks) :- length(Ks, 10), Ks ins 0..9, sum(Ks, #=, 77), Ks = [A,B|_], A #= B + 7, last(Ks, L), L #= A - 5, label(Ks).
old:key(Ks) :- length(Ks, 10), maplist(between(0,9), Ks), sum_list(Ks, 77), Ks = [A,B|_], A =:= B + 7, last(Ks, L), L =:= A - 5.
exercise('06/07 serial-keys', M) :- budget(3000000, once(M:key(Ks))), sum_list(Ks, 77).

% 06/09 two machines, tasks of 3,3,2,2,2 hours: taking them in order needs 7 hours, the best is 6
tasks([2,2,2,3,3]).
new:finish(End) :- tasks(Ds), length(Ds, N), length(Ss, N), Ss ins 0..20, End in 0..20, maplist(new:task(End), Ds, Ss, Ts), cumulative(Ts, [limit(2)]), once(labeling([min(End)], [End|Ss])).
new:task(End, D, S, task(S,D,_,1,_)) :- S + D #=< End.
old:finish(End) :- tasks(Ds), foldl(old:give, Ds, 0-0, A-B), End is max(A,B).
old:give(D, A-B, C) :- ( A =< B -> A1 is A+D, C = A1-B ; B1 is B+D, C = A-B1 ).
exercise('06/09 schedule', M) :- M:finish(End), End == 6.

% 06/10 the parcel must leave within 5 minutes of packing, and the van comes at 12
new:times(Van, [P,L]) :- [P,L] ins 0..60, L #>= P, L - P #=< 5, L #>= Van, label([P,L]).
old:times(Van, [P,L]) :- P = 0, L is max(P, Van), L - P =< 5.
exercise('06/10 time-windows', M) :- M:times(12, T), !, T == [7,12].

% 07/05 why: only the steps that count
r(up(X), (on(X), fed(X))). r(up(X), backup(X)). r(on(web), true). r(backup(web), true).
new:why(true, []) :- !.
new:why((A,B), P) :- !, new:why(A, P1), new:why(B, P2), append(P1, P2, P).
new:why(G, [G|P]) :- r(G, B), new:why(B, P).
old:why(G, Log) :- retractall(logged(_)), old:solve(G), findall(X, logged(X), Log).
old:solve(true) :- !.
old:solve((A,B)) :- !, old:solve(A), old:solve(B).
old:solve(G) :- assertz(logged(G)), r(G, B), old:solve(B).
:- dynamic logged/1.
exercise('07/05 why', M) :- once(M:why(up(web), P)), P == [up(web),backup(web)].

% 07/07 a stranger's query
new:safe_run((A,B)) :- !, new:safe_run(A), new:safe_run(B).
new:safe_run(call(G)) :- !, new:safe_run(G).
new:safe_run(G) :- ( memberchk(G, [member(_,_),_ = _,_ =.. _]) -> call(G) ; throw(not_allowed) ).
old:safe_run(Q) :- ( sub_term(G, Q), nonvar(G), functor(G, launch, _) -> throw(not_allowed) ; call(Q) ).
:- dynamic launched/0.
launch(_) :- assertz(launched).
exercise('07/07 sandbox', M) :-
    once(M:safe_run((member(X,[1,2]), X = 2))), retractall(launched),
    catch(ignore(M:safe_run((atom_concat(lau, nch, N), G =.. [N,1], call(G)))), _, true), \+ launched.

% 07/10 goals in an unhelpful order
new:run_all([]) :- !.
new:run_all(Gs) :- select(Y is E, Gs, Rest), ground(E), !, Y is E, new:run_all(Rest).
old:run_all([]).
old:run_all([G|Gs]) :- call(G), old:run_all(Gs).
exercise('07/10 wait-until-known', M) :- M:run_all([C is B*2, B is A+1, A is 3]), C == 8.

% 08/05 a game that can go round forever
:- table new:win/1.
new:win(X) :- move(X, Y), tnot(new:win(Y)).
old:win(X) :- move(X, Y), \+ old:win(Y).
move(a,b). move(b,c). move(d,e). move(e,d).
verdict(G, V) :- ( call_delays(G, D) -> ( D == true -> V = won ; V = undecided ) ; V = lost ).
exercise('08/05 neither-won-nor-lost', M) :- budget(100000, (verdict(M:win(b),V1), verdict(M:win(a),V2), verdict(M:win(d),V3))), [V1,V2,V3] == [won,lost,undecided].

% 08/06 pointers, with the assignments in an awkward order
:- table new:points/2.
new:points(V, O) :- assign(V, new(O)).
new:points(V, O) :- assign(V, var(W)), new:points(W, O).
assign(a, var(b)). assign(b, var(c)). assign(c, new(o1)). assign(c, var(a)).
old:points(V, O) :- findall(X-R, assign(X,R), As), foldl(old:one, As, [], T), member(V-O, T).
old:one(V-new(O), T, [V-O|T]).
old:one(V-var(W), T0, T) :- findall(V-O, member(W-O, T0), New), append(New, T0, T).
exercise('08/06 points-to', M) :- all(V-O, M:points(V,O), [a-o1,b-o1,c-o1]).

% ---- the control
ordinary('01/05', M) :- M:shared(ann, bob).
ordinary('02/04', M) :- M:look(ann, d(bob,2,d(ann,1,_)), V), !, V == 1.
ordinary('02/06', M) :- full(M, 1, 1, 0, S, C), S == 0, C == 1.
ordinary('02/07', M) :- M:mine(note(hi), [note(hi)]), \+ M:mine(note(no), [note(hi)]).
ordinary('02/10', M) :- M:two_runs([send(hello(n1))|_], _).
ordinary('03/04', M) :- once(M:fields(X, ;, [a,b,;,c])), X == [[a,b],[c]].
ordinary('03/06', M) :- once(M:assemble([none-jump(end),none-nop,end-nop], C)), C == [jump(2),nop,nop].
ordinary('03/07', M) :- M:fill(3, L), L == [3,2,1].
ordinary('03/08', M) :- once(M:groups([a,a,b], G)), G == [[a,a],[b]].
ordinary('03/09', M) :- once(M:street(S)), S = [H|_], H == h(yellow,norwegian,water).
ordinary('04/04', M) :- once(M:sorted([3,1,2], S)), S == [1,2,3].
ordinary('04/05', M) :- M:stray(tom), \+ M:stray(rex).
ordinary('04/06', M) :- once(M:grade(95, G)), G == high, once(M:grade(60, H)), H == mid.
ordinary('04/08', M) :- once(M:route(a, b, P)), P == [a,b].
ordinary('05/04', M) :- ( M == old -> old:next_word([copy,notes,to,photo], done) ; phrase(command, [copy,notes,to,photo]) ).
ordinary('06/06', M) :- once(M:queens(6, Qs)), length(Qs, 6).
ordinary('06/07', M) :- once(M:key([9,2,9,9,9,9,9,9,8,4])).
ordinary('06/09', M) :- M:finish(End), End >= 6, End =< 7.
ordinary('06/10', M) :- once(M:times(4, T)), T == [0,4].
ordinary('07/05', M) :- once(M:why(on(web), P)), P == [on(web)].
ordinary('07/07', M) :- once(M:safe_run((member(X,[1,2]), X = 2))), X == 2.
ordinary('07/10', M) :- M:run_all([A is 3, B is A+1]), B == 4.
ordinary('08/05', M) :- M:win(b), \+ M:win(c).
ordinary('08/06', M) :- once(M:points(c, O)), O == o1.

result(G, Limit, R) :-
    catch(( call_with_time_limit(Limit, G) -> R = yes ; R = no ), E, R0 = E),
    ( nonvar(R0) -> ( R0 = error(existence_error(_,W),_) -> R = broken(W) ; R = no ) ; true ).
main :-
    findall(E, clause(exercise(E,_),_), Es),
    findall(ok, ( member(E, Es), row(E) ), Oks), length(Es, N), length(Oks, K),
    format("~w of ~w: the old way answers its own question and fails the exercise's test~n", [K,N]).
row(E) :-
    sub_atom(E, 0, 5, _, Id),
    result(ordinary(Id,new), 30, A), result(ordinary(Id,old), 30, B), result(exercise(E,new), 4, C), result(exercise(E,old), 4, D),
    format("~w  ordinary question: new ~w, old ~w   test: new ~w, old ~w~n", [E,A,B,C,D]),
    [A,B,C,D] == [yes,yes,yes,no].
