:- use_module(exercise(06/01)).

question("How many items are in [a, b, c]?", size([a, b, c], N), bag(N, [3])).
question("Which lists have 3 items?", size(L, 3), bag(L, [[_, _, _]])).
question("What is the total of 3, 4 and 5?", total([3, 4, 5], S), bag(S, [12])).
question("Which number is missing, if 3, X and 5 make 12?", total([3, X, 5], 12), bag(X, [4])).
question("What is 100 degrees Celsius in Fahrenheit?", celsius(100, F), bag(F, [212])).
question("What is 68 degrees Fahrenheit in Celsius?", celsius(C, 68), bag(C, [20])).
question("At which temperature do both scales agree?", celsius(T, T), bag(T, [-40])).
question("Is 69 degrees Fahrenheit a whole number in Celsius?", celsius(_, 69), no).
