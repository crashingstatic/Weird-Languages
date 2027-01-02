:- module(a02_infer_types, [type_of/2]).

% Programs: num(3), var(x), fun(x, Body), call(F, Argument)
% Types:    int, (A -> B)

% TASK: write type_of(Program, Type). You'll want a helper with one more argument, for the
% variables and their types.
