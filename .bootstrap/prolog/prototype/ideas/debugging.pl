% 07/08: find the wrong rule. 05/07: two readings of the same text.
t(Name, G) :-
    statistics(cputime, T0),
    ( catch(call_with_time_limit(8, G), E, (print(E), nl, fail)) -> R = ok ; R = 'FAILED' ),
    statistics(cputime, T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n", [R,Name,T]).
% The bug: the third rule for insert never checks that Y is smaller than X.
r(sorted([]), true).
r(sorted([_]), true).
r(sorted([X,Y|T]), (leq(X,Y), sorted([Y|T]))).
r(insert(X,[],[X]), true).
r(insert(X,[Y|T],[X,Y|T]), leq(X,Y)).
r(insert(X,[Y|T],[Y|Z]), insert(X,T,Z)).
r(isort([],[]), true).
r(isort([X|T],S), (isort(T,S0), insert(X,S0,S))).
r(leq(X,Y), true) :- integer(X), integer(Y), X =< Y.
proof(true,true) :- !.
proof((A,B),(P,Q)) :- !, proof(A,P), proof(B,Q).
proof(H,node(H,P)) :-
r(H,B), proof(B,P).
blame(node(H,P), Culprit) :- \+ ok(H), ( child(P,C), blame(C,Culprit) -> true ; Culprit = H ).
child((P,Q),C) :- !, ( child(P,C) ; child(Q,C) ).
child(node(H,P),node(H,P)).
ok(insert(X,L,R)) :- msort([X|L],R). ok(isort(L,R)) :- msort(L,R). ok(leq(_,_)).
% ---- two parsers that disagree: first value wins, or last value wins
query([K=V|Ps]) --> word(K), "=", word(V), more(Ps).
more([]) --> [].
more([K=V|Ps]) --> "&", word(K), "=", word(V), more(Ps).
word(W) --> { member(W, [role,user,admin,id]) }, { atom_codes(W,Cs) }, Cs.
first_role(Ps,V) :- memberchk(role=V,Ps).
last_role(Ps,V) :- reverse(Ps,Rs), memberchk(role=V,Rs).
main :- t(wrong_rule, ( G = isort([3,1,2],S), proof(G, N), \+ ok(G), blame(N, C), print(S-C), nl )),
    t(parsers_disagree, ( length(Ps,_), phrase(query(Ps),Cs), first_role(Ps,V1), last_role(Ps,V2), V1 \== V2, format("~s ~w ~w~n",[Cs,V1,V2]) )).
