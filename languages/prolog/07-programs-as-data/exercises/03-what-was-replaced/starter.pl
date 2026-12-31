:- module(a07_what_was_replaced, [replaced/4]).

% replaced(?Old, ?New, +Before, ?After)
replaced(Old, New, Old, New).
replaced(Old, New, Before, After) :-
    dif(Before, Old),
    % TASK: take Before apart.
    ___,
    same_length(Parts0, Parts),
    % TASK: put After together, with the same name.
    ___,
    all_replaced(Old, New, Parts0, Parts).

% all_replaced(?Old, ?New, +Befores, ?Afters): the same, for each item of two lists
all_replaced(_, _, [], []).
all_replaced(Old, New, [B|Bs], [A|As]) :- ___.
