:- module(a02_equals_is_not_assignment, [area/3, formula/3, value/2, same_value/2]).

area(Width, Height, Area) :- Area is Width * Height.

% Nothing is calculated, so this one runs in both directions.
formula(Width, Height, Formula) :- Formula = Width * Height.

value(Formula, Number) :- Number is Formula.

% `is` only calculates on its right. So each formula needs its turn there, and the second time, N is
% already known.
same_value(Formula1, Formula2) :- N is Formula1, N is Formula2.
