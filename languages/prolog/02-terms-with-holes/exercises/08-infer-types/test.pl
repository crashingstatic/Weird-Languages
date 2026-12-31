:- use_module(exercise(02/08)).

question("What is the type of 3?", type_of(num(3), T), set(T, [int])).
question("What does (x => x)(3) give?", type_of(call(fun(x, var(x)), num(3)), T), set(T, [int])).
question("What is the type of x => x?", type_of(fun(x, var(x)), T), list(T, [(A -> A)])).
question("What is the type of x => y => x?", type_of(fun(x, fun(y, var(x))), T),
         list(T, [(A -> (_ -> A))])).
question("What is the type of f => f(3)?", type_of(fun(f, call(var(f), num(3))), T),
         list(T, [((int -> B) -> B)])).
question("What is the type of f => g => x => f(g(x))?",
         type_of(fun(f, fun(g, fun(x, call(var(f), call(var(g), var(x)))))), T),
         list(T, [((B -> C) -> ((A -> B) -> (A -> C)))])).
question("Does the inner x count in x => x => x?", type_of(fun(x, fun(x, var(x))), T),
         list(T, [(_ -> (A -> A))])).
question("Can you call 3?", type_of(call(num(3), num(4)), _), no).
question("Does an unknown variable have a type?", type_of(fun(x, var(y)), _), no).
question("Does x => x(x) have a type?", type_of(fun(x, call(var(x), var(x))), _), no).
