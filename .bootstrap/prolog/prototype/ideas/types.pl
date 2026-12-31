% 02/08 and 07/09: infer types, then write programs from types.
% The six types are from Haskell's exercise 01/07.
t(Name, G) :-
    statistics(cputime, T0),
    ( catch(call_with_time_limit(8, G), E, (print(E), nl, fail)) -> R = ok ; R = 'FAILED' ),
    statistics(cputime, T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n", [R,Name,T]).
prove(G, A->B, lam(X,M), D) :- length(G, N), X = x(N), prove([X:A|G], B, M, D).
prove(G, (A,B), pair(M,N), D) :- prove(G, A, M, D), prove(G, B, N, D).
prove(G, T, M, s(D)) :- atom(T), member(X:XT, G), use(XT, T, G, X, M, D).
use(T, T, _, M, M, _).
use(A->B, T, G, F, M, D) :- prove(G, A, N, D), use(B, T, G, app(F,N), M, D).
use((A,_), T, G, F, M, D) :- use(A, T, G, fst(F), M, D).
use((_,B), T, G, F, M, D) :- use(B, T, G, snd(F), M, D).
type(G, x(N), T) :- memberchk(x(N):T0, G), T = T0.
type(G, app(F,A), T) :- type(G, F, A1->T), type(G, A, A1).
type(G, lam(X,B), A->T) :- type([X:A|G], B, T).
type(G, pair(M,N), (A,B)) :- type(G, M, A), type(G, N, B).
type(G, fst(M), A) :- type(G, M, (A,_)).
type(G, snd(M), B) :- type(G, M, (_,B)).
haskell(swapArgs, (a->b->c)->b->a->c).
haskell(always, a->b->a).
haskell(pipe, (a->b)->(b->c)->a->c).
haskell(both, (a->b)->(a->c)->a->(b,c)).
haskell(unpack, (a->b->c)->(a,b)->c).
haskell(share, (a->b->c)->(a->b)->a->c).
main :- D = s(s(s(s(z)))),
    forall(haskell(Name, T), t(Name, ( findall(M, prove([],T,M,D), L), sort(L, [M1]), type([],M1,T), print(M1), nl ))),
    t(nothing_has_type_a_to_b, \+ prove([], a->b, _, D)),
    set_prolog_flag(occurs_check, false), t(self_application_is_typed_without_occurs_check, type([],lam(x(0),app(x(0),x(0))),_)),
    set_prolog_flag(occurs_check, true), t(and_rejected_with_it, \+ type([],lam(x(0),app(x(0),x(0))),_)).
