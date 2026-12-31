% The exercises added in the revision: 02/06, 03/06, 03/09, 05/04, 06/08, 07/03 and 08/05.
:- use_module(library(clpfd)).
t(Name, G) :- statistics(cputime,T0), ( catch(call_with_time_limit(8,G),E,(print(E),nl,fail)) -> R=ok ; R='FAILED' ), statistics(cputime,T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n",[R,Name,T]).
% labels before they exist: Label-Instruction lines <-> code with addresses
assemble(Prog, Code) :- same_length(Prog, Code), same_length(Prog, Labels), lines(Prog, Labels, Labels, Code).
lines([], [], _, []).
lines([L-I|Is], [L|Ls], All, [C|Cs]) :- code(I, All, C), lines(Is, Ls, All, Cs).
code(nop, _, nop).
code(add(N), _, add(N)).
code(jump(L), All, jump(A)) :- nth0(A, All, L), L \== none.
% a street with holes (the zebra puzzle)
next(A, B, L) :- append(_, [A,B|_], L).
next(A, B, L) :- append(_, [B,A|_], L).
zebra(Owner, Water) :-
    S = [h(_,norwegian,_,_,_),_,h(_,_,_,milk,_),_,_],                 % color, person, pet, drink, brand
    member(h(red,english,_,_,_), S), member(h(_,spanish,dog,_,_), S), member(h(green,_,_,coffee,_), S), member(h(_,ukrainian,_,tea,_), S),
    append(_, [h(ivory,_,_,_,_),h(green,_,_,_,_)|_], S), member(h(_,_,snails,_,oldgold), S), member(h(yellow,_,_,_,kools), S),
    next(h(_,_,_,_,chesterfield), h(_,_,fox,_,_), S), next(h(_,_,_,_,kools), h(_,_,horse,_,_), S), member(h(_,_,_,juice,luckystrike), S),
    member(h(_,japanese,_,_,parliament), S), next(h(_,norwegian,_,_,_), h(blue,_,_,_,_), S),
    member(h(_,Owner,zebra,_,_), S), member(h(_,Water,_,water,_), S).
% finish my sentence
command(copy(F,T)) --> [copy], file(F), [to], file(T).
command(delete(F)) --> [delete], file(F).
command(show(W)) --> [show], what(W).
file(F) --> [F], { member(F, [notes,photo]) }.
what(files) --> [files].
what(size(F)) --> [size,of], file(F).
next_word(Typed, W) :- append(Typed, [W|_], Line), phrase(command(_), Line).
% three truth values
:- table win/1.
win(X) :- move(X, Y), tnot(win(Y)).
move(a,b). move(b,c). move(d,e). move(e,d). move(f,d). move(f,b). move(g,a). move(e,g).
truth(G, V) :- ( call_delays(G, D) -> ( D == true -> V = true ; V = undefined ) ; V = false ).
% gates run backward
and(0,0,0). and(0,1,0). and(1,0,0). and(1,1,1).
xor(0,0,0). xor(0,1,1). xor(1,0,1). xor(1,1,0).
or(0,0,0). or(0,1,1). or(1,0,1). or(1,1,1).
full(A,B,C,S,D) :- xor(A,B,X), xor(X,C,S), and(A,B,P), and(X,C,Q), or(P,Q,D).
add2(b(A1,A0), b(B1,B0), b(C,S1,S0)) :- full(A0,B0,0,S0,K), full(A1,B1,K,S1,C).
% what was replaced
replaced(X, Y, X, Y).
replaced(X, Y, A, B) :- nonvar(A), A =.. [F|As], same_length(As, Bs), B =.. [F|Bs], maplist(replaced(X,Y), As, Bs), \+ ( nonvar(X), A = X ).
% fit the formula: price = Qty*Unit, minus Off when Qty >= Min
price(p(Unit,Min,Off), Q, P) :- B #<==> (Q #>= Min), P #= Q*Unit - B*Off.
dom(p(U,M,O)) :- U in 1..20, M in 2..12, O in 1..30.
fits(R, Ex) :- dom(R), maplist(ex(R), Ex).
ex(R, Q-P) :- price(R, Q, P).
tells(Ex, Q) :- Q in 1..15, fits(R1, Ex), fits(R2, Ex), price(R1,Q,P1), price(R2,Q,P2), P1 #\= P2, R1=..[_|V1], R2=..[_|V2], append([[Q],V1,V2],Vs), label(Vs).
main :-
 t(assemble, (assemble([none-jump(end),top-add(1),none-jump(top),end-nop], C), print(C), nl, C==[jump(3),add(1),jump(1),nop])),
 t(disassemble, (assemble(Pr,[jump(3),add(1),jump(1),nop]), Pr=[_-jump(E),T-add(1),_-jump(T1),E1-nop], E==E1, T==T1, print(Pr), nl)),
 t(no_such_label, \+ assemble([none-jump(nowhere),none-nop], _)),
 t(assemble_all, (findall(C1, assemble([none-jump(end),top-add(1),none-jump(top),end-nop], C1), L1), length(L1, N1), print(answers(N1)), nl)),
 t(zebra, (findall(O-W, zebra(O,W), Zs), print(Zs), nl)),
 t(next_words, (findall(W2, next_word([copy,notes],W2), W2s), findall(W3,next_word([show],W3),W3s0), sort(W3s0,W3s), findall(W4,next_word([],W4),W4s0), sort(W4s0,W4s), print([W2s,W3s,W4s]), nl)),
 t(game, (findall(P-V, (member(P,[a,b,c,d,e,f,g]), truth(win(P),V)), Vs), print(Vs), nl)),
 t(add, (add2(b(1,1),b(0,1),R), print(R), nl)), t(subtract, (findall(B, add2(b(0,1),B,b(1,0,0)), Bs), print(Bs), nl)), t(all_sums_to_3, (findall(A5+B5, add2(A5,B5,b(0,1,1)), S3), length(S3,4))),
 t(replace, (findall(B6,replaced(x,1,f(x,g(x,y)),B6),L6), print(L6), nl)), t(what_was, (findall(X7-Y7,replaced(X7,Y7,f(x,g(x,y)),f(1,g(1,y))),L7), print(L7), nl)),
 t(fit, (Ex=[1-7,3-21,8-46], findall(R8, (fits(R8,Ex), R8=..[_|V8], label(V8)), L8), length(L8,N8), print(N8-L8), nl)),
 t(tells, (once(tells([1-7,3-21,8-46],Q9)), print(ask(Q9)), nl)), t(fit_after, (findall(R0,(fits(R0,[1-7,3-21,8-46,6-32,5-35]),R0=..[_|V0],label(V0)),L0), print(L0), nl)), t(tells_nothing, \+ tells([1-7,3-21,8-46,6-32,5-35],_)).
