:- use_module(exercise(01/05)).

question("Do Ann and Bob share a birthday?", share_birthday(ann, bob), yes).
question("Do Ann and Cat share a birthday?", share_birthday(ann, cat), no).
question("Does Ann share a birthday with herself?", share_birthday(ann, ann), no).
question("Who has the same birthday as Ann?", share_birthday(ann, Who), set(Who, [bob])).
question("Does anyone have the same birthday as Dan?", share_birthday(dan, _), no).
question("Which pairs share a birthday?", share_birthday(A, B),
         set(A-B, [ann-bob, bob-ann, cat-eva, eva-cat])).
question("When do they need two cakes?", needs_two_cakes(Day), set(Day, [may_1, june_2])).
