:- module(a02_equals_is_not_assignment, [area/3, formula/3, value/2, next/2]).

area(Width, Height, Area) :- Area is Width * Height.

% Nothing is calculated, so this one runs in both directions.
formula(Width, Height, Formula) :- Formula = Width * Height.

value(Formula, Number) :- Number is Formula.

% Not N = N + 1, but a second name. The old value is still there.
next(N, Next) :- Next is N + 1.
