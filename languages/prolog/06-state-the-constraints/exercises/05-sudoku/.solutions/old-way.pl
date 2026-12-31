:- module(a06_sudoku, [sudoku/1]).

:- use_module(library(clpfd)).

% The old way: go through the cells. Try a digit, check it against all cells that are filled, and
% go back if there's no other.
sudoku(Rows) :-
    length(Rows, 9), maplist(same_length(Rows), Rows),
    findall(R/C, ( between(1, 9, R), between(1, 9, C) ), Places),
    append(Rows, Cells), pair_up(Places, Cells, Board),
    fill(Board, Board).

pair_up([], [], []).
pair_up([P|Ps], [C|Cs], [P-C|Rest]) :- pair_up(Ps, Cs, Rest).

fill([], _).
fill([Place-Cell|Rest], Board) :- between(1, 9, Cell), fits(Board, Place, Cell), fill(Rest, Board).

fits([], _, _).
fits([Place-Cell|Rest], Here, Digit) :-
    (   nonvar(Cell), Cell =:= Digit, sees(Place, Here) -> fail
    ;   fits(Rest, Here, Digit) ).

sees(R1/C1, R2/C2) :-
    R1/C1 \== R2/C2, ( R1 =:= R2 ; C1 =:= C2 ; (R1-1)//3 =:= (R2-1)//3, (C1-1)//3 =:= (C2-1)//3 ),
    !.
