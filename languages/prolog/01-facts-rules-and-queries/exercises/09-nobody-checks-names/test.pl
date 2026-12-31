:- use_module(exercise(01/09)).

% Add a fact, ask a question, and take the fact away again.
with(Fact, Question) :-
    setup_call_cleanup(assertz(a01_nobody_checks_names:Fact), Question,
                       retract(a01_nobody_checks_names:Fact)).

question("Which facts make no sense?", problem(Fact),
         set(Fact, [booking(ann, libary, tuesday), booking(rob, lab, friday), key(cat, attic)])).
question("Is Ann's booking on Monday a problem?", problem(booking(ann, library, monday)), no).
question("Which of Cat's keys are a problem?", problem(key(cat, Room)), set(Room, [attic])).
question("What if someone adds a booking for the lap?",
         with(booking(bob, lap, sunday), problem(booking(Who, lap, Day))),
         set(Who-Day, [bob-sunday])).
question("What if someone gives Kat a key?", with(key(kat, lab), problem(key(kat, Room))),
         set(Room, [lab])).
