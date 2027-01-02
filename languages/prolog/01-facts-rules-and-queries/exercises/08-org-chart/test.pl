:- use_module(exercise(01/08)).

% Add a fact, ask a question, and take the fact away again.
hire(Manager, Person, Question) :-
    setup_call_cleanup(assertz(a01_org_chart:manages(Manager, Person)), Question,
                       retract(a01_org_chart:manages(Manager, Person))).

question("Who is directly under Kim?", manages(kim, P), set(P, [max, nora])).
question("Who is above Pia?", over(Boss, pia), set(Boss, [dana, kim, max])).
question("Who is under Kim?", over(kim, P), set(P, [max, nora, pia])).
question("Is Lee above Pia?", over(lee, pia), no).
question("Who are Max's peers?", peers(max, P), set(P, [nora])).
question("Is Max his own peer?", peers(max, max), no).
question("Who is on the same level as Omar?", same_level(omar, P), set(P, [max, nora])).
question("Is Omar on his own level?", same_level(omar, omar), no).
question("Is anyone on the same level as Pia?", same_level(pia, _), no).
question("If Omar hires Quinn, who is on Pia's level?", hire(omar, quinn, same_level(pia, P)),
         set(P, [quinn])).
question("Who is above both Pia and Omar?", shared_boss(pia, omar, Boss), set(Boss, [dana])).
question("Who is above both Pia and Nora?", shared_boss(pia, nora, Boss), set(Boss, [dana, kim])).
question("If Pia hires Quinn, who is above Quinn?", hire(pia, quinn, over(Boss, quinn)),
         set(Boss, [dana, kim, max, pia])).
question("If Lee hires Quinn, who are Omar's peers?", hire(lee, quinn, peers(omar, P)),
         set(P, [quinn])).
