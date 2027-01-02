:- module(a01_either_way, [next_to/2, connected/2]).

border(portugal, spain).
border(spain, france).
border(france, italy).

ferry(france, england).

% Two rules, and both count. Neither one is the "default".
%
% `next_to(X, Y) :- next_to(Y, X).` is just as true, and your Clojure engine would have worked with
% it. That started from the facts, and stopped when nothing new came out. Prolog starts from the
% question, and this rule answers it with the same question.
next_to(X, Y) :- border(X, Y).
next_to(X, Y) :- border(Y, X).

connected(X, Y) :- next_to(X, Y) ; ferry(X, Y) ; ferry(Y, X).
