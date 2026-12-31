:- module(capstone_trust, [fooled/2]).
:- use_module(exercise(02/07), [same_description/2]).
:- use_module(exercise(capstone/plays)).

% fooled(+Claim, +Play): Me finished, but You didn't take part, or not with Me, or not with the same N.
fooled(trusts(Me, You, N), Play) :-
    Play = play(Roles, _, _, _),
    member(Role, Roles), Role = role(_, Me, _, _), honest(Role), finished(Role, Play),
    \+ ( member(Other, Roles), Other = role(_, You, _, _), agree(['A', 'B', N], Role, Other) ).

% agree(+Names, +Role1, +Role2): both have seen the same for each of the Names.
agree([], _, _).
agree([Name|Names], Role1, Role2) :-
    value(Name, Role1, Value1), value(Name, Role2, Value2), same_description(Value1, Value2),
    agree(Names, Role1, Role2).
