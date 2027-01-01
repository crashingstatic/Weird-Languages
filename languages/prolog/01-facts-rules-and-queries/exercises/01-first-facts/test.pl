:- use_module(exercise(01/01)).

question("Does Ada teach logic?", teaches(ada, logic), yes).
question("Does Ada teach chess?", teaches(ada, chess), no).
question("Does Alan teach dancing?", teaches(alan, dancing), no).
question("What does Grace teach?", teaches(grace, What), set(What, [compilers, networks])).
question("Who teaches logic?", teaches(Who, logic), set(Who, [ada, alan, kurt])).
question("Who can teach dancing?", teaches(Who, dancing), set(Who, [kurt])).
question("Who teaches what?", teaches(Who, What),
         set(Who-What,
             [ada-logic, alan-chess, alan-logic, grace-compilers, grace-networks, kurt-_])).
