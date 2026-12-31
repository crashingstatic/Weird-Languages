:- use_module(exercise(06/05)).

easy([[5,3,_, _,7,_, _,_,_],
      [6,_,_, 1,9,5, _,_,_],
      [_,9,8, _,_,_, _,6,_],

      [8,_,_, _,6,_, _,_,3],
      [4,_,_, 8,_,3, _,_,1],
      [7,_,_, _,2,_, _,_,6],

      [_,6,_, _,_,_, 2,8,_],
      [_,_,_, 4,1,9, _,_,5],
      [_,_,_, _,8,_, _,7,9]]).

% This one was made to be hard for programs that go from cell to cell.
hard([[_,_,_, _,_,_, _,_,_],
      [_,_,_, _,_,3, _,8,5],
      [_,_,1, _,2,_, _,_,_],

      [_,_,_, 5,_,7, _,_,_],
      [_,_,4, _,_,_, 1,_,_],
      [_,9,_, _,_,_, _,_,_],

      [5,_,_, _,_,_, _,7,3],
      [_,_,2, _,1,_, _,_,_],
      [_,_,_, _,4,_, _,_,9]]).

% The easy one, solved, without three numbers in the first row and the ones below them.
two_ways([[5,_,4, 6,_,8, _,1,2],
          [6,_,2, 1,_,5, _,4,8],
          [1,9,8, 3,4,2, 5,6,7],

          [8,5,9, 7,6,1, 4,2,3],
          [4,2,6, 8,5,3, 7,9,1],
          [7,1,3, 9,2,4, 8,5,6],

          [9,6,1, 5,3,7, 2,8,4],
          [2,8,7, 4,1,9, 6,3,5],
          [3,4,5, 2,8,6, 1,7,9]]).

count(Puzzle, N) :- findall(x, sudoku(Puzzle), Xs), length(Xs, N).

question("What's the first row of the easy puzzle?", ( easy(P), sudoku(P), P = [Row|_] ),
         first(Row, [5,3,4,6,7,8,9,1,2])).
question("How many solutions does the easy puzzle have?", ( easy(P), count(P, N) ), first(N, 1)).
question("How many solutions does a puzzle with six holes have?", ( two_ways(P), count(P, N) ),
         first(N, 2)).
question("Is there a solution if a row has two 5s?", ( easy(P), P = [[_,_,5|_]|_], sudoku(P) ), no).
question("Is there a solution if a block has two 9s?", ( easy(P), P = [[_,_,9|_]|_], sudoku(P) ),
         no).
question("What's the first row of the hard puzzle?", ( hard(P), sudoku(P), P = [Row|_] ),
         first(Row, [9,8,7,6,5,4,3,2,1])).
