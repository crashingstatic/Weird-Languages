:- use_module(exercise(01/04)).

question("Can Ann read the plan?", can_read(ann, plan), yes).
question("Can Ann read the diary?", can_read(ann, diary), no).
question("Can Bob read the roster?", can_read(bob, roster), yes).
question("Can Cat read the menu?", can_read(cat, menu), yes).
question("What can Ann read?", can_read(ann, File), set(File, [menu, plan, roster])).
question("What can Cat read?", can_read(cat, File), set(File, [menu])).
question("Who can read the passwords?", can_read(User, passwords), set(User, [bob])).
question("Who can read the menu?", can_read(User, menu), set(User, [ann, bob, cat])).
question("Who can read what?", can_read(User, File),
         set(User-File,
             [ann-menu, ann-plan, ann-roster, bob-diary, bob-menu, bob-passwords, bob-roster,
              cat-menu])).
