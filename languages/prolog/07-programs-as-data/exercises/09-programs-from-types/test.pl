:- use_module(exercise(07/09)).

% Is this really the type of the program?
has_type(Scope, var(Name), Type) :-
    once(member(Name-Type0, Scope)), unify_with_occurs_check(Type0, Type).
has_type(Scope, fun(Name, Body), (A -> B)) :- has_type([Name-A|Scope], Body, B).
has_type(Scope, call(F, X), B) :- has_type(Scope, F, (A -> B)), has_type(Scope, X, A).
has_type(Scope, pair(X, Y), both(A, B)) :- has_type(Scope, X, A), has_type(Scope, Y, B).
has_type(Scope, first(P), A) :- has_type(Scope, P, both(A, _)).
has_type(Scope, second(P), B) :- has_type(Scope, P, both(_, B)).

% Types is a list of the right number of programs: all of them have this type.
all_right(Max, Type, Count) :-
    findall(P, program_for(Max, Type, P), Ps), length(Ps, Count),
    \+ ( member(P, Ps), \+ has_type([], P, Type) ).

question("Which program has the type a -> b -> a?", program_for(4, (a -> (b -> a)), P),
         bag(P, [fun(x1, fun(x2, var(x1)))])).
question("How many have the type a -> a -> a?", all_right(3, (a -> (a -> a)), N), bag(N, [2])).
question("Which has the type both(a, b) -> both(b, a)?",
         program_for(4, (both(a, b) -> both(b, a)), P),
         bag(P, [fun(x1, pair(second(var(x1)), first(var(x1))))])).
question("How many swap the arguments: (a -> b -> c) -> b -> a -> c?",
         all_right(4, ((a -> (b -> c)) -> (b -> (a -> c))), N), bag(N, [1])).
question("How many join two functions: (a -> b) -> (b -> c) -> a -> c?",
         all_right(4, ((a -> b) -> ((b -> c) -> (a -> c))), N), bag(N, [1])).
question("How many give both results: (a -> b) -> (a -> c) -> a -> both(b, c)?",
         all_right(5, ((a -> b) -> ((a -> c) -> (a -> both(b, c)))), N), bag(N, [1])).
question("How many take a pair instead: (a -> b -> c) -> both(a, b) -> c?",
         all_right(4, ((a -> (b -> c)) -> (both(a, b) -> c)), N), bag(N, [1])).
question("How many share an argument: (a -> b -> c) -> (a -> b) -> a -> c?",
         all_right(5, ((a -> (b -> c)) -> ((a -> b) -> (a -> c))), N), bag(N, [1])).
question("Is there one for a -> b?", program_for(7, (a -> b), _), no).
question("Is there one for ((a -> b) -> a) -> a?", program_for(7, (((a -> b) -> a) -> a), _), no).
