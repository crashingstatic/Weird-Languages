:- use_module(exercise(07/07)).

allowed([member/2, append/3, (=)/2, (=..)/2, (<)/2, (is)/2, atom_concat/3]).

% The state of the door after a stranger's question, whatever became of the question.
door_after(Goal, Door) :-
    nb_setval(door, closed), allowed(Allowed),
    catch(ignore(safe_call(Allowed, Goal)), _, true),
    nb_getval(door, Door).

% The name of the bad goal, in two halves
trick(( atom_concat(nb_, setval, Name), Goal =.. [Name, door, open], call(Goal) )).

question("Which numbers in [1, 5, 7] are larger than 3?",
         ( allowed(As), safe_call(As, ( member(X, [1, 5, 7]), 3 < X )) ), bag(X, [5, 7])).
question("Do or and not work?",
         ( allowed(As), safe_call(As, ( ( X = a ; X = b ; X = c ), \+ X = b )) ), bag(X, [a, c])).
question("What does a stranger get for opening the door?",
         ( allowed(As), safe_call(As, ( member(_, [1]), nb_setval(door, open) )) ),
         error(not_allowed(nb_setval/2))).
question("Is the door closed after that?",
         door_after(( member(_, [1]), nb_setval(door, open) ), Door), bag(Door, [closed])).
question("Is it closed if the bad goal is inside \\+?", door_after(\+ nb_setval(door, open), Door),
         bag(Door, [closed])).
question("Is it closed if the name is put together later?", ( trick(G), door_after(G, Door) ),
         bag(Door, [closed])).
question("What does the stranger get for that?", ( allowed(As), trick(G), safe_call(As, G) ),
         error(not_allowed(nb_setval/2))).
question("Is it closed if the goal comes out of a list?",
         door_after(( member(G, [true, nb_setval(door, open)]), call(G), 1 < 0 ), Door),
         bag(Door, [closed])).
question("What do you get for a hole?", ( allowed(As), safe_call(As, _) ), error(_)).
