:- use_module(exercise(06/09)).

jobs([job(a, 2, []), job(b, 2, []), job(c, 2, []), job(d, 3, []), job(e, 3, [])]).
house([job(walls, 4, []), job(roof, 2, [walls]), job(garden, 3, []),
       job(paint, 2, [walls]), job(fence, 3, [garden])]).

% good(Jobs, Machines, Starts, End): is this a plan?
good(Jobs, Machines, Starts, End) :-
    same_length(Jobs, Starts),
    \+ ( member(job(N, H, _), Jobs), \+ ( member(N-S, Starts), S >= 0, S + H =< End ) ),
    \+ ( member(job(N, _, As), Jobs), member(A, As), member(job(A, H, _), Jobs),
        member(N-S, Starts), member(A-S1, Starts), S < S1 + H ),
    \+ ( between(0, End, T),
         findall(N, ( member(job(N, H, _), Jobs), member(N-S, Starts), S =< T, T < S + H ), Busy),
         length(Busy, B), B > Machines ).

question("When are three jobs done on one machine?",
         plan([job(a, 2, []), job(b, 1, []), job(c, 4, [])], 1, _, End), first(End, 7)).
question("When are two jobs done on two machines, if b needs a?",
         plan([job(a, 2, []), job(b, 3, [a])], 2, Starts, End), first(Starts-End, [a-0, b-2]-5)).
question("When are the five jobs done on two machines?", ( jobs(Js), plan(Js, 2, _, End) ),
         first(End, 6)).
question("Is that a real plan?",
         ( jobs(Js), once(plan(Js, 2, Starts, End)), good(Js, 2, Starts, End) ), yes).
question("Could they be done after 5 hours?", ( jobs(Js), plan(Js, 2, _, 5) ), no).
question("When is the house done, with two teams?", ( house(Js), plan(Js, 2, _, End) ),
         first(End, 8)).
question("Is that a real plan, too?",
         ( house(Js), once(plan(Js, 2, Starts, End)), good(Js, 2, Starts, End) ), yes).
question("When is it done with three teams?", ( house(Js), plan(Js, 3, _, End) ), first(End, 6)).
