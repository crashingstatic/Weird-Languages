% Aspects 01 to 04, 07 and 08: attack paths, dictionaries, races, cuts, tables.
t(Name, G) :-
    statistics(cputime, T0),
    ( catch(call_with_time_limit(8, G), E, (print(E), nl, fail)) -> R = ok ; R = 'FAILED' ),
    statistics(cputime, T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n", [R,Name,T]).
% 02: a dictionary that fills itself in
look(K, t(L,K1,V1,R), V) :- ( K = K1 -> V = V1 ; K @< K1 -> look(K,L,V) ; look(K,R,V) ).
% 04: first match wins, with and without a cut
rule(1, _, 22, deny).
rule(2, lan, _, allow).
rule(3, _, 443, allow).
rule(4, _, _, deny).
verdict_cut(From, Port, V) :- rule(_, From, Port, V), !.
verdict(From, Port, V) :- rule(N, From, Port, V), \+ ( rule(M, From, Port, _), M < N ).
from(lan).
from(internet).
port(22).
port(80).
port(443).
% 03: races
mix([], []).
mix(Ls, [X|Xs]) :- select([X|T], Ls, Rest), ( T == [] -> mix(Rest, Xs) ; mix([T|Rest], Xs) ).
run([], S, S).
run([read(R)|Is], B-Rs, S) :- run(Is, B-[R=B|Rs], S).
run([write(R,D)|Is], _-Rs, S) :- memberchk(R=V, Rs), B1 is V+D, run(Is, B1-Rs, S).
:- discontiguous start/2, step/3, copy/2, new/2.
% 08: pointer analysis in four rules
:- table points/2, heap/2.
points(V, O) :- new(V, O).
points(V, O) :- copy(V, W), points(W, O).
points(V, O) :- load(V, W), points(W, P), heap(P, O).
heap(P, O) :- store(V, W), points(V, P), points(W, O).
new(a, o1).
new(b, o2).
copy(c, a).
store(c, b).
load(d, a).
copy(a, e).
copy(e, a).
new(f, o3).
% 08: can two processes be inside at once?  broken lock (check, then set) and Peterson
:- table reach/2.
reach(P, S) :- start(P, S).
reach(P, S) :- reach(P, S0), step(P, S0, S).
start(naive, s(idle,idle,free)).
step(naive, s(idle,Q,free), s(ready,Q,free)).
step(naive, s(ready,Q,_), s(in,Q,taken)).
step(naive, s(in,Q,_), s(idle,Q,free)).
step(naive, s(P,idle,free), s(P,ready,free)).
step(naive, s(P,ready,_), s(P,in,taken)).
step(naive, s(P,in,_), s(P,idle,free)).
start(peterson, p(idle,idle,no,no,1)).
step(peterson, p(idle,Q,_,B,T), p(want,Q,yes,B,T)).
step(peterson, p(want,Q,A,B,_), p(wait,Q,A,B,2)).
step(peterson, p(wait,Q,A,B,T), p(in,Q,A,B,T)) :- ( B == no ; T == 1 ).
step(peterson, p(in,Q,_,B,T), p(idle,Q,no,B,T)).
step(peterson, p(P,idle,A,_,T), p(P,want,A,yes,T)).
step(peterson, p(P,want,A,B,_), p(P,wait,A,B,1)).
step(peterson, p(P,wait,A,B,T), p(P,in,A,B,T)) :- ( A == no ; T == 2 ).
step(peterson, p(P,in,A,_,T), p(P,idle,A,no,T)).
bad(naive, s(in,in,_)).
bad(peterson, p(in,in,_,_,_)).
% 01 + 07: attack paths, then why
r(r1, runs_code(H), (open(H, S), hole(S))).
r(r2, runs_code(H), (runs_code(G), link(G, H), key(G, H))).
f(open(web, nginx_old)).
f(hole(nginx_old)).
f(link(web, db)).
f(key(web, db)).
f(link(db, vault)).
why(true, _, []).
why((A,B), D, (P,Q)) :- why(A, D, P), why(B, D, Q).
why(G, _, fact(G)) :- G \= (_,_), G \= true, f(G).
why(G, D, G-by(R,P)) :- D > 0, D1 is D-1, G \= (_,_), G \= true, r(R, G, B), why(B, D1, P).
% 07: an agenda that waits for unknowns
pending(Gs, Gs) :- \+ ( member(A-_, Gs), nonvar(A) ), !.
pending(Gs, Left) :- select(A-B, Gs, Rest), nonvar(A), !, one(A, B, New), append(New, Rest, G1), pending(G1, Left).
one(f(X,Y), B, [X-B,Y-B]).
one(z, _, []).
% 05: left recursion by hand
mx(X,Y,X) :- X >= Y, !.
mx(_,Y,Y).
% ---- water jugs, iterative deepening with length/2
move(X-Y, fill_a, 3-Y) :- X<3.
move(X-Y, fill_b, X-5) :- Y<5.
move(_-Y, empty_a, 0-Y).
move(X-_, empty_b, X-0).
move(X-Y, a_to_b, X1-Y1) :- P is min(X,5-Y), P>0, X1 is X-P, Y1 is Y+P.
move(X-Y, b_to_a, X1-Y1) :- P is min(Y,3-X), P>0, X1 is X+P, Y1 is Y-P.
path(S,[],S).
path(S,[M|Ms],G) :- move(S,M,S1), path(S1,Ms,G).
% ---- tabling
:- table route/2.
route(X,Y) :- route(X,Z), way(Z,Y).
route(X,Y) :- way(X,Y).
way(a,b). way(b,c). way(c,a). way(c,d).
:- table dist(_,_,min).
dist(X,Y,1) :- way(X,Y).
dist(X,Y,N) :- dist(X,Z,N0), way(Z,Y), N is N0+1.
% ---- synthesis: swap two registers without a third
exec([],S,S).
exec([I|Is],S0,S) :- ins(I,S0,S1), exec(Is,S1,S).
ins(add(a,b),[A,B],[C,B]) :- C is A+B.
ins(add(b,a),[A,B],[A,C]) :- C is A+B.
ins(sub(a,b),[A,B],[C,B]) :- C is A-B.
ins(sub(b,a),[A,B],[A,C]) :- C is B-A.
ins(neg(a),[A,B],[C,B]) :- C is -A.
ins(neg(b),[A,B],[A,C]) :- C is -B.
main :- t(dictionary, (look(bob,D,1), look(ann,D,2), look(bob,D,V), V==1, D=t(L,bob,1,_), nonvar(L))),
 t(cut_says, (findall(P, (port(P), verdict_cut(internet,P,allow)), Ps), print(Ps), nl)), t(no_cut, (findall(F-P2, (from(F),port(P2),verdict(F,P2,allow)), Q), print(Q), nl)),
 t(race, (T1=[read(x),write(x,-10)], T2=[read(y),write(y,-20)], findall(B, (mix([T1,T2],O), run(O,100-[],B-_)), Bs), sort(0,@>=,Bs,S), sort(Bs,S1), print(S-S1), nl)),
 t(which_order, (mix([[a1,a2],[b1]],[a1,b1,a2]), \+ mix([[a1,a2],[b1]],[a2,b1,a1]))),
 t(points_to, (findall(V9-O9, points(V9,O9), L9), sort(L9,M9), print(M9), nl)),
 t(naive_lock, (reach(naive,S5), bad(naive,S5))), t(peterson, (\+ (reach(peterson,S6), bad(peterson,S6)), findall(S7,reach(peterson,S7),L7), length(L7,N7), print(states(N7)), nl)),
 t(why, (once(why(runs_code(db), 5, Pf)), print(Pf), nl)), t(why_not_vault, \+ why(runs_code(vault), 5, _)), t(who, (findall(H, why(runs_code(H),5,_), Hs), print(Hs), nl)),
 t(agenda, (pending([X-g,Y-g,f(X2,z)-g],Lf), length(Lf,3), var(X), var(Y), var(X2))),
 t(cut_max, ( \+ \+ mx(5,3,3) )),
 t(jugs, (length(Mv,_), path(0-0,Mv,_-4), print(Mv), nl)), t(cycle, (findall(Y3, route(a,Y3), L3), msort(L3,[a,b,c,d]))), t(shortest, (dist(a,d,N3), N3 == 3)),
 t(swap_registers, (length(Pr,_), exec(Pr,[3,10],[10,3]), exec(Pr,[-7,2],[2,-7]), print(Pr), nl)).
