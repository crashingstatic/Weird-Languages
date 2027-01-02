:- use_module(exercise(06/02)).

question("What do S, M and O have to be, before you try anything?",
         ( puzzle([S,_,_,_,M,O,_,_]), true ), bag([S, M, O], [[9, 1, 0]])).
question("What is the solution?", solved([S,E,N,D,M,O,R,Y]),
         bag([S,E,N,D,M,O,R,Y], [[9,5,6,7,1,0,8,2]])).
question("Can E be 4?", solved([_,4,_,_,_,_,_,_]), no).
question("Is there a solution where S and M are the same?", solved([X,_,_,_,X,_,_,_]), no).
