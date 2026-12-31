:- use_module(exercise(06/03)).
:- use_module(library(clpfd)).

question("Is 4539 1488 0343 6467 valid?", valid([4,5,3,9,1,4,8,8,0,3,4,3,6,4,6,7]), yes).
question("Is it still valid if the last digit is 8?", valid([4,5,3,9,1,4,8,8,0,3,4,3,6,4,6,8]), no).
question("Which last digit does 799 2739 871 get?", ( valid([7,9,9,2,7,3,9,8,7,1,X]), label([X]) ),
         bag(X, [3])).
question("Which digit is worn off in 4539 1488 X343 6467?",
         ( valid([4,5,3,9,1,4,8,8,X,3,4,3,6,4,6,7]), label([X]) ), bag(X, [0])).
question("Which neighbors can be swapped without anyone noticing?",
         ( valid([A, B, 1, C]), valid([B, A, 1, C]), A #< B, label([A, B, C]) ), set(A-B, [0-9])).
