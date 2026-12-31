:- module(finder, [load/2, protocol//2, msg//1, role_steps/6, opened/2, makes/2, solve/2,
                   attack/3, replay/2, leaks/2, report/1, main/0]).
% Prototype of the Prolog capstone: find attacks on security protocols.
:- use_module(library(clpfd)).
:- use_module(library(dcg/basics), [blank//0, eos//0, integer//1, string_without//2]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- set_prolog_flag(occurs_check, true).

% ------------------------------------------------ 1. the notation, read and printed
protocol(Ms, Cs) --> gap, lines(Ms, Cs).
lines([], []) --> eos, !.
lines(Ms, Cs) --> line(L), gap, { add(L, Ms, Cs, Ms1, Cs1) }, lines(Ms1, Cs1).
add(msg(A,B,M), [msg(A,B,M)|Ms], Cs, Ms, Cs).
add(claim(C), Ms, [C|Cs], Ms, Cs).
line(claim(secret(N,R)))   --> "secret ", name(N), " of ", name(R).
line(claim(trusts(R,P,N))) --> name(R), " trusts ", name(P), " on ", name(N).
line(claim(recent(N,R,W))) --> "recent ", name(N), " for ", name(R), " within ", integer(W).
line(claim(window(W)))     --> "window ", integer(W).
line(claim(leaked(M)))     --> "leaked ", msg(M).
line(claim(servers(N)))    --> "servers ", integer(N).
line(msg(A,B,M))           --> name(A), " -> ", name(B), ": ", msg(M).
gap --> blank, !, gap.
gap --> "#", !, string_without(`\n`, _), gap.
gap --> [].
msg(pair(X,Y)) --> part(X), ", ", msg(Y).      % say the shape first, or printing never ends
msg(X) --> part(X).
part(enc(M,K)) --> "{", msg(M), "}", key(K).
part(K) --> key(K).
key(pk(A))  --> "pk(", name(A), ")".
key(k(A,B)) --> "k(", name(A), ",", name(B), ")".
key(pair(X,Y)) --> "(", msg(pair(X,Y)), ")".
key(N) --> name(N).
name(N) --> { nonvar(N) }, !, { atom(N), atom_codes(N, Cs) }, Cs.
name(N) --> csym(C), csyms(Cs), { atom_codes(N, [C|Cs]) }.
csyms([C|Cs]) --> csym(C), !, csyms(Cs).
csyms([]) --> [].
csym(C) --> [C], { code_type(C, csym) }.
load(File, p(Ms, Cs)) :- read_file_to_codes(File, Text, []), once(phrase(protocol(Ms, Cs), Text)).

% ------------------------------------------------ 2. what one player sends and expects
% Whatever the player can't know yet is a variable.
role_steps([], _, _, E, E, []).
role_steps([msg(A,B,M)|Ms], R, Run, E0, E, Steps) :-
    (   A == R -> view(M, send, R, Run, E0, E1, T), Steps = [send(T)|Ss]
    ;   B == R -> view(M, recv, R, Run, E0, E1, T), Steps = [recv(T)|Ss]
    ;   E1 = E0, Steps = Ss ),
    role_steps(Ms, R, Run, E1, E, Ss).
view(now, _, _, _, E, E, time(_)) :- !.
view(N, D, _, Run, E0, E, T) :- atom(N), !,
    (   memberchk(N=T0, E0) -> T = T0, E = E0
    ;   E = [N=T|E0], ( D == send -> T = n(N,Run) ; true ) ).
view(enc(M,K), _, _, _, E, E, T) :- memberchk(enc(M,K)=T0, E), !, T = T0.      % pass it on unopened
view(enc(M,K), recv, R, _, E, [enc(M,K)=T|E], T) :- \+ can_read(K, R), !.
view(M, D, R, Run, E0, E, T) :- M =.. [F|As], views(As, D, R, Run, E0, E, Bs), T =.. [F|Bs].
views([], _, _, _, E, E, []).
views([A|As], D, R, Run, E0, E, [B|Bs]) :- view(A, D, R, Run, E0, E1, B), views(As, D, R, Run, E1, E, Bs).
can_read(pk(R), R).
can_read(k(R,_), R).
can_read(k(_,R), R).
can_read(K, _) :- atom(K).

% ------------------------------------------------ 3. what the attacker can read and build
opened(K0, K) :- member(M, K0), nonvar(M), inside(M, K0, N), \+ has(N, K0), !, opened([N|K0], K).
opened(K, K).
inside(pair(X,_), _, X).
inside(pair(_,Y), _, Y).
inside(enc(X,Key), K, X) :- opens(Key, K).
opens(Key, _) :- var(Key), !.                  % still unknown, so the attacker chose it
opens(pk(A), _) :- !, A == eve.
opens(Key, K) :- makes(Key, K).
has(M, K) :- member(X, K), X == M, !.
makes(M, _) :- var(M), !.
makes(M, K) :- has(M, K), !.
makes(M, _) :- free(M), !.
makes(pair(X,Y), K) :- makes(X, K), makes(Y, K).
makes(enc(X,Y), K) :- makes(X, K), makes(Y, K).
free(A) :- atom(A).
free(pk(_)).
free(time(_)).
free(k(A,B)) :- ( A == eve ; B == eve ), !.

% ------------------------------------------------ 4. decide as late as possible
% A goal M-K: the attacker must produce M from K. Goals about unknowns wait.
solve(Gs, Gs) :- \+ ( member(M-_, Gs), nonvar(M) ), !.
solve(Gs, Left) :-
    select(M-K, Gs, Rest), nonvar(M), !,
    make(M, K, New), append(New, Rest, Gs1), solve(Gs1, Left).
make(M, K0, []) :- ground(M), opened(K0, K), makes(M, K), !.
make(M, K0, []) :- opened(K0, K), member(X, K), nonvar(X), X = M.
make(pair(X,Y), K, [X-K,Y-K]).
make(enc(X,Y), K, [X-K,Y-K]).
make(k(eve,_), _, []).
make(k(_,eve), _, []).
make(pk(_), _, []).
make(time(_), _, []).

% ------------------------------------------------ 5. every order of events
% run(Id, Who, Role, Env, Steps), state(Goals, Known, Clock, Window)
go(0, Runs, S, Runs, S, []).
go(N, Runs0, state(G0,K0,T0,W), Runs, S, Trace) :-
    N > 0, N1 is N-1,
    select(run(Id,Who,R,E,[recv(M)|Ss]), Runs0, Others),
    \+ same_but_earlier(Id, R, E, Others),
    T #>= T0, T #=< 60, timely(M, T, W),
    solve([M-K0|G0], G), agent('A', E), agent('B', E),
    sends(Ss, Id-Who, T, K0, Rest, K, Sent),
    append([event(Id,Who,T,recv(M))|Sent], More, Trace),
    go(N1, [run(Id,Who,R,E,Rest)|Others], state(G,K,T,W), Runs, S, More).
% The attacker loses nothing when players send as soon as they can.
sends([send(M)|Ss], Id-Who, T, K0, Rest, K, [event(Id,Who,T,send(M))|Es]) :- !,
    times(M, Ts), maplist(=(T), Ts), sends(Ss, Id-Who, T, [M|K0], Rest, K, Es).
sends(Ss, _, _, K, Ss, K, []).
starts([], K, [], K, []).
starts([run(Id,Who,R,E,Ss)|Rs], K0, [run(Id,Who,R,E,Rest)|Rs1], K, Trace) :-
    T in 0..60, sends(Ss, Id-Who, T, K0, Rest, K1, Es), append(Es, More, Trace), starts(Rs, K1, Rs1, K, More).
% Servers that haven't started are interchangeable, so only the first may start.
same_but_earlier(Id, 'S', E, Others) :- unused(E), member(run(Id1,_,'S',E1,_), Others), Id1 < Id, unused(E1).
unused(E) :- memberchk('A'=A, E), var(A).
agent(R, E) :- ( memberchk(R=N, E) -> member(N, [alice,bob,eve]) ; true ).
times(M, []) :- var(M), !.
times(time(T), [T]) :- !.
times(M, Ts) :- M =.. [_|As], maplist(times, As, Tss), append(Tss, Ts).
timely(M, T, W) :- times(M, Ts), maplist(timely_(T, W), Ts).
timely_(T, W, X) :- X #>= 0, X #=< T, T - X #=< W.

% ------------------------------------------------ 6. claims
attack(p(Ms, Cs), Claim, Trace) :-
    leaks(Cs, K0), ( memberchk(window(W), Cs) -> true ; W = 60 ),
    findall(C, cast(Ms, Cs, C), Casts),
    Casts = [C1|_], findall(x, ( member(r(_,R,_), C1), member(msg(_,R,_), Ms) ), Most), length(Most, Max),
    between(0, Max, N), member(Cast, Casts),
    maplist(start(Ms), Cast, Runs0), starts(Runs0, K0, Runs1, K, Tr0),
    go(N, Runs1, state([],K,0,W), Runs, S, Tr1), append(Tr0, Tr1, Trace),
    broken(Claim, Runs, S, Trace).
start(Ms, r(Id,R,E0), run(Id,Who,R,E,Steps)) :- memberchk(R=Who, E0), role_steps(Ms, R, Id, E0, E, Steps).
cast(Ms, Cs, [r(1,'A',['A'=alice,'B'=P|S]), r(2,'B',['A'=alice,'B'=bob|S])|Servers]) :-
    (   member(msg(X,Y,_), Ms), ( X == 'S' ; Y == 'S' ) ->
        S = ['S'=server], ( memberchk(servers(N), Cs) -> true ; N = 1 ), numlist(1, N, Is), maplist(server, Is, Servers)
    ;   S = [], Servers = [] ),
    member(P, [bob,eve]).
server(I, r(Id,'S',['A'=_,'B'=_,'S'=server])) :- Id is I+2.
leaks(Cs, [alice,bob,eve,server|Old]) :- findall(M, member(leaked(M), Cs), Ms), maplist(old, Ms, Old).
old('A', alice) :- !.
old('B', bob) :- !.
old('S', server) :- !.
old(N, n(N,old)) :- atom(N), !.
old(M, T) :- M =.. [F|As], maplist(old, As, Bs), T =.. [F|Bs].

honest(E) :- \+ ( member(R, ['A','B']), memberchk(R=V, E), V == eve ).
% A value you made is yours at once. One you were sent counts when you finish.
broken(secret(N,R), Runs, state(G,K,_,_), _) :-
    member(run(Id,_,R,E,Left), Runs), honest(E), memberchk(N=V, E),
    ( Left == [] -> true ; V == n(N,Id) ), solve([V-K|G], _).
broken(trusts(R,P,N), Runs, _, _) :-
    member(run(_,Me,R,E,[]), Runs), honest(E), memberchk(N=V, E), memberchk(P=You, E),
    \+ ( member(run(_,You1,P,E1,_), Runs), You1 == You, memberchk(R=Me1, E1), Me1 == Me, memberchk(N=V1, E1), V1 == V ).
broken(recent(N,R,Max), Runs, _, Trace) :-
    member(run(Id,_,R,E,[]), Runs), honest(E), memberchk(N=V, E), V = n(_,Maker),
    memberchk(event(Maker,_,T0,send(_)), Trace), last(Trace, event(Id,_,T,_)), T - T0 #> Max,
    maplist(event_times, Trace, Tss), append(Tss, Ts), once(label([T|Ts])).
event_times(event(_,_,T,S), [T|Ts]) :- S =.. [_,M], times(M, Ts).

% ------------------------------------------------ 7. check an attack without the solver
replay(Trace0, K) :- copy_term(Trace0, Trace, _), term_variables(Trace, Vs), maplist(=(eve), Vs), replay_(Trace, K).
replay_([], _).
replay_([event(_,_,_,send(M))|Es], K) :- replay_(Es, [M|K]).
replay_([event(_,_,_,recv(M))|Es], K0) :- opened(K0, K), makes(M, K), replay_(Es, K0).

% ------------------------------------------------ 8. explain
% sent(StepNumber, Message). Whole messages first, then parts of one, then built.
how(M, _, [knows(M)]) :- ( var(M) ; free(M) ), !.
how(M, Sent, [same(N)]) :- member(sent(N,X), Sent), X == M, !.
how(M, Sent, [part(M,N)]) :- member(sent(N,X), Sent), findall(Y, member(sent(_,Y), Sent), K), within(X, K, M), !.
how(M, Sent, How) :- M =.. [_,X,Y], how(X, Sent, H1), how(Y, Sent, H2), append(H1, H2, How).
within(X, _, M) :- X == M.
within(X, K, M) :- nonvar(X), opened(K, K1), inside(X, K1, Y), within(Y, K, M).

report(File) :-
    load(File, p(Ms, Cs)), format("~w~n", [File]),
    forall(( member(C, Cs), \+ functor(C, leaked, _), \+ functor(C, window, _), \+ functor(C, servers, _) ),
           ( statistics(inferences, I0), ( attack(p(Ms,Cs), C, Tr) -> true ; Tr = none ),
             statistics(inferences, I1), I is I1-I0, leaks(Cs, K0), findall(sent(0,M), member(M, K0), S0),
             ( Tr == none -> format("  no attack found on: ~w  (~D steps of work)~n", [C, I])
             ; format("  BROKEN: ~w  (~D steps of work)~n", [C, I]), show(Tr, 1, S0) ) )).
show([], _, _).
show([event(Id,Who,T,S)|Es], N, Sent) :-
    S =.. [Do,M], text(M, X), ( integer(T) -> format(atom(At), "[minute ~d] ", [T]) ; At = '' ),
    (   Do == send -> format("   ~d. ~w~w (run ~w) sends    ~w~n", [N,At,Who,Id,X]), Sent1 = [sent(N,M)|Sent]
    ;   how(M, Sent, H0), sort(H0, H), maplist(words, H, Ws), atomic_list_concat(Ws, ', ', W), Sent1 = Sent,
        format("   ~d. ~w~w (run ~w) accepts  ~w~n        eve uses: ~w~n", [N,At,Who,Id,X,W]) ),
    N1 is N+1, show(Es, N1, Sent1).
words(same(0), 'an old message') :- !.
words(same(N), W) :- format(atom(W), "step ~d unchanged", [N]).
words(part(M,0), W) :- !, text(M, X), format(atom(W), "~w, which leaked", [X]).
words(part(M,N), W) :- text(M, X), format(atom(W), "~w from step ~d", [X,N]).
words(knows(M), X) :- text(M, X).
text(M, X) :- plain(M, P), once(phrase(msg(P), Cs)), atom_codes(X, Cs).
plain(V, anything) :- var(V), !.
plain(n(N,_), N) :- !.
plain(time(T), X) :- !, ( integer(T) -> format(atom(X), "t~d", [T]) ; X = now ).
plain(M, P) :- M =.. [F|As], maplist(plain, As, Bs), P =.. [F|Bs].
main :- current_prolog_flag(argv, Fs), maplist(report, Fs).
