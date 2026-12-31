% Aspects 03, 05 and 07: grammars, gadgets, a safe interpreter, every order.
t(Name, G) :-
    statistics(cputime, T0),
    ( catch(call_with_time_limit(8, G), E, (print(E), nl, fail)) -> R = ok ; R = 'FAILED' ),
    statistics(cputime, T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n", [R,Name,T]).
% left recursion in a grammar, tabled
:- table expr//1, term//1.
expr(X-Y) --> expr(X), "-", term(Y).
expr(X) --> term(X).
term(X/Y) --> term(X), "/", num(Y).
term(X) --> num(X).
num(N) --> [C], { code_type(C, digit(N)) }.
% bytes and gadgets
code([I|Is]) --> instr(I), code(Is).
code([]) --> [].
reg(eax,0).
reg(ecx,1).
reg(edx,2).
reg(ebx,3).
instr(ret) --> [0xC3].
instr(push(R)) --> { reg(R,N), B is 0x50+N }, [B].
instr(pop(R)) --> { reg(R,N), B is 0x58+N }, [B].
instr(mov(R,D)) --> { reg(R,N), B is 0xB8+N }, [B,D,0,0,0].
gadget(Bytes, Off, Is) :- append(Pre, Rest, Bytes), length(Pre, Off), between(1, 4, N), length(Front, N), append(Front, [0xC3|_], Rest), phrase(code(Is0), Front), append(Is0,[ret],Is).
% a safe interpreter
ok(member(_,_)).
ok(append(_,_,_)).
ok(_ is _).
ok(_ > _).
ok(_ = _).
safe(true). safe((A,B)) :- safe(A), safe(B). safe((A;B)) :- ( safe(A) ; safe(B) ).
safe(G) :- G \= true, G \= (_,_), G \= (_;_), ( ok(G) -> call(G) ; throw(not_allowed(G)) ).
% every order
mix([], []).
mix(Ls, [X|Xs]) :- select([X|T], Ls, Rest), ( T == [] -> mix(Rest, Xs) ; mix([T|Rest], Xs) ).
% difference list / list with a hole
main :- t(minus, (phrase(expr(E1), `8-3-2`), print(E1), nl, E1 = (8-3)-2, V is E1, V =:= 3)), t(div, (phrase(expr(E2), `8/4/2-1`), print(E2), nl)),
 t(gadgets, (findall(O-G, gadget([0xB8,0x59,0,0,0,0x5A,0xC3,0xBB,0x58,0xC3,0,0,0xC3],O,G), Gs), print(Gs), nl)),
 t(gadgets2, (findall(O-G, gadget([0xBB,0x58,0,0,0,0xB8,0xC3,0,0,0,0x59,0xC3],O,G), Gs2), print(Gs2), nl)),
 t(roundtrip, (Is=[mov(eax,7),push(ecx),pop(ebx),ret], phrase(code(Is),Bs), once(phrase(code(Js),Bs)), Js==Is, print(Bs), nl)),
 t(safe_ok, (safe((member(X,[1,2,3]), X > 1, Y is X*2)), Y =:= 4)), t(safe_blocks, catch((safe((member(_,[1]), shell(ls))),fail), not_allowed(shell(ls)), true)),
 t(mix, (findall(M, mix([[a,b],[x,y]], M), Ms), length(Ms, 6), sort(Ms,S), length(S,6))),
 t(negation_order, (\+ (\+ member(Q,[a]), Q = b), (Q2 = b, \+ member(Q2,[a])))), t(dif_order, (dif(Z,a), Z = b)),
 t(occurs, (X9 = f(X9))), t(occurs_checked, \+ unify_with_occurs_check(X8, f(X8))).
