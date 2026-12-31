:- module(a06_sudoku, [sudoku/1]).

:- use_module(library(clpfd)).

% sudoku(?Rows): nine lists of nine
sudoku(Rows) :-
    length(Rows, 9),
    maplist(same_length(Rows), Rows),
    append(Rows, Cells), Cells ins 1..9,
    maplist(all_distinct, Rows),
    transpose(Rows, Columns), maplist(all_distinct, Columns),
    Rows = [R1, R2, R3, R4, R5, R6, R7, R8, R9],
    blocks(R1, R2, R3), blocks(R4, R5, R6), blocks(R7, R8, R9),
    labeling([ff], Cells).

% blocks(?Row1, ?Row2, ?Row3): the blocks in these three rows
blocks([], [], []).
blocks([A, B, C|Row1], [D, E, F|Row2], [G, H, I|Row3]) :-
    all_distinct([A, B, C, D, E, F, G, H, I]),
    blocks(Row1, Row2, Row3).
