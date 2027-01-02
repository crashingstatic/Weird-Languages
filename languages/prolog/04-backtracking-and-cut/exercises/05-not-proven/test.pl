:- use_module(exercise(04/05)).

question("Is Tom a stray?", stray(tom), yes).
question("Is Rex a stray?", stray(rex), no).
question("Which pets are strays?", stray(P), set(P, [tom, kit])).
question("Are Ann and Bob strangers?", strangers(bob, ann), no).
question("Who are Cat's strangers?", strangers(cat, X), set(X, [ann, bob])).
question("Which people are strangers?", strangers(A, B),
         set(A-B, [ann-cat, bob-cat, cat-ann, cat-bob])).
question("Is c absent from [a, b]?", absent(c, [a, b]), yes).
question("Is a absent from [a, b]?", absent(a, [a, b]), no).
question("X is absent from [a, b]. Can it be c?", ( absent(X, [a, b]), X = c ), yes).
question("X is absent from [a, b]. Can it be b?", ( absent(X, [a, b]), X = b ), no).
