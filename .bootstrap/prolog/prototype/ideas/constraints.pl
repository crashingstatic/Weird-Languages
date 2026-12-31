% Aspects 03 and 06: relations that count, puzzles, keys, schedules.
:- use_module(library(clpfd)).
t(Name, G) :-
    statistics(cputime, T0),
    ( catch(call_with_time_limit(8, G), E, (print(E), nl, fail)) -> R = ok ; R = 'FAILED' ),
    statistics(cputime, T1), T is round((T1-T0)*1000), format("~w  ~w  (~D ms)~n", [R,Name,T]).
% run-length: one relation
runs([], []).
runs([X|Xs], [X*N|Rs]) :- N #>= 1, N #= N0 + 1, more(Xs, X, N0, Rest), runs_after(X, Rest, Rs).
more(Rest, _, 0, Rest).
more([X|Xs], X, N, Rest) :- N #> 0, N0 #= N - 1, more(Xs, X, N0, Rest).
runs_after(_, [], []).
runs_after(X, [Y|Ys], Rs) :- dif(X, Y), runs([Y|Ys], Rs).
% keygen: check a serial, or make one
serial([A,B,C,D,E,F]) :- [A,B,C,D,E,F] ins 0..9, A + B #= D * 2, (A*7 + B*3 + C*5) mod 11 #= E, F #= (A+B+C+D+E) mod 10, C #> A, D #\= 0.
% allocation size that wraps
wraps(N, Size, Got) :- N in 1..0xFFFFFFFF, Real #= N * Size, Got #= Real mod 0x100000000, Got #< Real, Got #>= 64, Got #=< 128.
% puzzle: SICP 4.3.2
dwell([B,C,F,M,S]) :- [B,C,F,M,S] ins 1..5, all_different([B,C,F,M,S]), B #\= 5, C #\= 1, F #\= 5, F #\= 1, M #> C, abs(S-F) #\= 1, abs(F-C) #\= 1, label([B,C,F,M,S]).
% ---- sudoku
sudoku(Rows) :- length(Rows,9), maplist(same_length(Rows),Rows), append(Rows,Vs), Vs ins 1..9, maplist(all_distinct,Rows), transpose(Rows,Cols), maplist(all_distinct,Cols), Rows=[A,B,C,D,E,F,G,H,I], blocks(A,B,C), blocks(D,E,F), blocks(G,H,I), maplist(labeling([ff]),Rows).
blocks([],[],[]).
blocks([A,B,C|X],[D,E,F|Y],[G,H,I|Z]) :- all_distinct([A,B,C,D,E,F,G,H,I]), blocks(X,Y,Z).
hard([[8,_,_,_,_,_,_,_,_],[_,_,3,6,_,_,_,_,_],[_,7,_,_,9,_,2,_,_],[_,5,_,_,_,7,_,_,_],[_,_,_,_,4,5,7,_,_],[_,_,_,1,_,_,_,3,_],[_,_,1,_,_,_,_,6,8],[_,_,8,5,_,_,_,1,_],[_,9,_,_,_,_,4,_,_]]).
smm([S,E,N,D,M,O,R,Y]) :- Vs=[S,E,N,D,M,O,R,Y], Vs ins 0..9, all_different(Vs), S*1000+E*100+N*10+D+M*1000+O*100+R*10+E #= M*10000+O*1000+N*100+E*10+Y, M#\=0, S#\=0, label(Vs).
% ---- Luhn, forwards and backwards
luhn(Ds) :- reverse(Ds, Rs), sum_l(Rs, 0, S), S mod 10 #= 0.
sum_l([],S,S).
sum_l([A],S0,S) :- S #= S0+A.
sum_l([A,B|T],S0,S) :- D #= 2*B, V #= D // 10 + D mod 10, S1 #= S0+A+V, sum_l(T,S1,S).
% ---- scheduling
plan(Ss, End) :- Ts=[task(S1,3,_,2,_),task(S2,2,_,1,_),task(S3,4,_,2,_),task(S4,1,_,3,_)], Ss=[S1,S2,S3,S4], Ss ins 0..20, cumulative(Ts,[limit(3)]), S3 #>= S2+2, End #= max(max(S1+3,S2+2),max(S3+4,S4+1)), labeling([min(End)],Ss).
main :- t(encode, (runs([a,a,b,c,c,c],R1), print(R1), nl)), t(decode, (runs(X1,[a*2,b*1,c*3]), print(X1), nl)),
 t(decode_ends, (findall(X,runs(X,[a*2,b*1]),L), length(L,1))), t(encode_ends, (findall(X,runs([a,a,b],X),L2), length(L2,1))),
 t(bad_runs, \+ runs(_, [a*1,a*1])), t(all_len2, (findall(Xs-Rs,(length(Xs,2),runs(Xs,Rs)),L3), print(L3), nl)),
 t(keygen, (Ks=[_,_,_,_,_,_], findall(Ks,(serial(Ks),label(Ks)),L4), length(L4,N4), L4=[K1|_], print(N4-K1), nl)),
 t(wraps, (wraps(N5,24,G5), labeling([ff],[N5]), print(N5-G5), nl)), t(dwelling, (findall(D,dwell(D),Ds), print(Ds), nl)),
 t(sudoku, (hard(H), sudoku(H), H = [[8,1,2|_]|_])), t(send_more, (smm(Sm), Sm == [9,5,6,7,1,0,8,2])),
 t(luhn_missing_digit, (LX=[4,5,3,9,1,4,8,8,_,3,4,3,6,4,6,7], LX ins 0..9, luhn(LX), findall(LX, label(LX), [L0]), print(L0), nl)),
 t(schedule, (once(plan(Ss,End)), print(Ss-End), nl)).
