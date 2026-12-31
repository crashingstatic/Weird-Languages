:- use_module(exercise(07/06)).
:- use_module(programs, []).

% The accesses from last year. Two of them weren't allowed.
last_year([may(ann, read, budget), may(ann, write, budget), may(bob, read, manual),
           may(gus, read, manual),
           may(cat, read, budget), may(dora, read, manual)]).

% Call a rule by the name of its first condition.
about(_-Body, Name) :- ( Body = (First, _) -> true ; First = Body ), functor(First, Name, _).

unused_about(Goals, Name) :- unused(programs, Goals, Rule), about(Rule, Name).

question("Which rules does nobody need, if nobody asks?", unused_about([], Name),
         set(Name, [in_group, owns, guest, contractor, manager, employee])).
question("Which rules are unused if Ann writes the budget?",
         unused_about([may(ann, write, budget)], Name),
         set(Name, [in_group, guest, contractor, manager, employee])).
question("Which rules did nobody need last year?", ( last_year(Gs), unused_about(Gs, Name) ),
         set(Name, [contractor, manager])).
question("Which rules are unused if everyone reads the manual?",
         unused_about([may(_, read, manual)], Name), set(Name, [owns, contractor, manager])).
question("Does a refused request use a rule?", unused_about([may(cat, write, budget)], Name),
         set(Name, [in_group, owns, guest, contractor, manager, employee])).
