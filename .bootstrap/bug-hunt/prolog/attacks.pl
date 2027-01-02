:- use_module(server).
:- use_module(library(time)).
s(Client, Line) :- catch(call_with_time_limit(2, answer(Client, Line, A)), E, A = E), format("  ~w: ~w  ->  ~q~n", [Client, Line, A]).
a(Name, Requests) :- start, format("~w~n", [Name]), forall(member(C:L, Requests), s(C, L)), total(T), ( balance(bob, B) -> true ; B = gone ), format("  [bob has ~w, all coins: ~w]~n", [B, T]).
:- initialization((
  a("ordinary", [nobody:"login ann tulip", nobody:"login ann rose", bob:"read 1", ann:"read 2", bob:"pay ann 5 for lunch", bob:"pay ann 50", root:"block bob", bob:"pay ann 1", nobody:"login bob rose", bob:"find [T]>>sub_string(T,_,_,_,\"lunch\")"]),
  a("1 a password that is a variable", [nobody:"login root P"]),
  a("2 blocked, and still root", [root:"block root", nobody:"rights root", root:"read 1"]),
  a("3 pays what he hasn't got", [bob:"pay ann 1000 for the car"]),
  a("4 pays somebody who doesn't exist", [bob:"pay nobody_here 5"]),
  a("5 a condition that is put together later", [bob:"find [_]>>(atom_concat(sh,ell,G),C=..[G,\"echo\\tthis\\truns\\ton\\tthe\\tserver\"],call(C))"]),
  a("6 read with a variable", [bob:"read Id"]),
  halt)).
