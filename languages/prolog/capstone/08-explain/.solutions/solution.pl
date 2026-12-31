:- module(capstone_explain, [explain/3, real/2, slowly/2, disagreement/4]).
:- use_module(exercise(07/05), [why/3, rests_on/2]).
:- use_module(exercise(08/09), [counterexample/5]).
:- use_module(exercise(08/10), [break_in/4]).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/3)).
:- use_module(exercise(capstone/4), []).

% filled(+Play, -Filled): a copy, with something that Eve knows in every hole
filled(Play, Filled) :- copy_term(Play, Filled), term_variables(Filled, Holes), all_eve(Holes).

all_eve([]).
all_eve([eve|Holes]) :- all_eve(Holes).

% explain(+Play, ?N, -Sources)
explain(Play, N, Sources) :-
    filled(Play, play(_, Trace, _, _)),
    append(Before, [event(_, _, recv(M))|_], Trace), length([_|Before], N),
    heard(Before, Heard), pieces(Heard, Pieces),
    once(why(capstone_wait, make(M, Pieces), Proof)),
    % In milestone 4, each piece that's used ends up in an X = M.
    findall(Piece-K, ( rests_on(Proof, Piece = _), first_read(Piece, Before, K) ), All),
    list_to_set(All, Sources).

% first_read(+Piece, +Trace, -K): message number K gave Eve this Piece.
first_read(Piece, Trace, K) :-
    append(Start, _, Trace), heard(Start, Heard), pieces(Heard, Pieces), member(Piece, Pieces), !,
    length(Start, K).

% real(+Claim, +Play)
real(Claim, Play) :-
    filled(Play, play(Roles, Trace, _, _)),
    replayed(Trace, []),
    ( Claim = secret(N, Player) -> heard(Trace, Heard), known_to_eve(N, Player, Roles, Heard) ; true ).

replayed([], _).
replayed([event(_, _, send(M))|Trace], Heard) :- replayed(Trace, [M|Heard]).
replayed([event(_, _, recv(M))|Trace], Heard) :- can_make(Heard, M), replayed(Trace, Heard).

known_to_eve(N, Player, Roles, Heard) :-
    member(Role, Roles), Role = role(_, Player, _, _), value(N, Role, Value),
    can_make(Heard, Value), !.

% slowly(+Claim, +Steps)
slowly(secret(N, Player), Steps) :-
    cast(Steps, [], Roles),
    select(Role, Roles, Others), Role = role(Run, Player, _, _), honest(Role), value(N, Role, Value),
    actions(Role, Own), all_actions(Others, Runs),
    % The attacker from 08/10 wants to finish the first run. So the first run ends with Eve
    % handing over the secret.
    (   Value == n(N, Run) -> Wanted = [[recv(Value)], Own|Runs]
    ;   append(Own, [recv(Value)], First), Wanted = [First|Runs] ),
    break_in(Wanted, [alice, bob, eve, server, pk(alice), pk(bob), pk(eve)], 3, _), !.

all_actions([], []).
all_actions([Role|Roles], [Actions|Runs]) :- actions(Role, Actions), all_actions(Roles, Runs).

% actions(+Role, -Actions): the events of Role, without the run and the time
actions(role(_, _, _, Events), Actions) :- without_times(Events, Actions).

without_times([], []).
without_times([event(_, _, Action)|Events], [Action|Actions]) :- without_times(Events, Actions).

:- meta_predicate disagreement(3, +, +, -), says_broken(3, +, +).

% disagreement(:Tool, +Claim, +Items, -Steps)
disagreement(Tool, Claim, Items, Steps) :-
    counterexample(3, Items, says_broken(Tool, Claim), slowly(Claim), Steps).

says_broken(Tool, Claim, Steps) :- call(Tool, protocol(Steps, [Claim], []), Claim, _), !.
