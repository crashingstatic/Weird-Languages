:- module(capstone_time, [schedule/4, attack/3]).
:- use_module(library(clpfd)).
:- use_module(library(occurs), [sub_term/2]).
:- use_module(exercise(capstone/plays)).
:- use_module(exercise(capstone/5)).
:- use_module(exercise(capstone/6)).

% schedule(+Settings, +Last, ?Play, -Times): Times is all times in Play that matter, with
% constraints on them. The clock runs from 0 to Last.
schedule(Settings, Last, play(Roles, Trace, _, _), Times) :-
    in_order(Trace, 0, Last, Minutes),
    findall(Max, member(window(Max), Settings), Windows),
    read_in_time(Roles, Windows, Last, Read),
    append(Minutes, Read, Times).

% in_order(+Trace, ?Now, +Last, -Minutes): no event is before Now, or before the one in front of it.
in_order([], _, _, []).
in_order([event(_, T, _)|Trace], Now, Last, [T|Minutes]) :-
    T in 0..Last, T #>= Now, in_order(Trace, T, Last, Minutes).

read_in_time([], _, _, []).
read_in_time([role(_, _, Names, _)|Roles], Windows, Last, Read) :-
    read_times(Names, Windows, Last, Read1), read_in_time(Roles, Windows, Last, Read2),
    append(Read1, Read2, Read).

% now(T)=time(X) means that a player saw the time X in a message at the time T.
read_times([], _, _, []).
read_times([Name=Value|Names], Windows, Last, Read) :-
    (   Name = now(T) ->
        Value = time(X), X in 0..Last, X #=< T, not_too_old(Windows, T, X), Read = [X|Read1]
    ;   Read = Read1 ),
    read_times(Names, Windows, Last, Read1).

not_too_old([], _, _).
not_too_old([Max|Windows], T, X) :- T - X #=< Max, not_too_old(Windows, T, X).

% attack(+Protocol, +Claim, -Play)
attack(Protocol, Claim, Play) :-
    Protocol = protocol(_, _, Settings),
    play(Protocol, Play),
    broken(Claim, Settings, Play, Times),
    once(label(Times)).

% Without a claim about time, everything can happen in the same minute.
broken(Claim, Settings, Play, Times) :- learned(Claim, Play), schedule(Settings, 0, Play, Times).
broken(Claim, Settings, Play, Times) :- fooled(Claim, Play), schedule(Settings, 0, Play, Times).
broken(recent(N, Player, Max), Settings, Play, Times) :-
    Play = play(Roles, Trace, _, _),
    member(Role, Roles), Role = role(Run, Player, _, _), honest(Role), finished(Role, Play),
    value(N, Role, Value), first_sent(Value, Trace, Made),
    last_time(Trace, Run, Done),
    % The clock starts when N is made. One minute too many is enough.
    Last is Max + 1,
    schedule(Settings, Last, Play, Times),
    Done - Made #> Max.

% first_sent(+Value, +Trace, -T): whoever made this Value sent it at T for the first time.
first_sent(Value, Trace, T) :-
    nonvar(Value), Value = n(_, Maker),
    once(( member(event(Maker, T, send(M)), Trace), sub_term(Part, M), Part == Value )).

last_time(Trace, Run, T) :- reverse(Trace, Last), once(member(event(Run, T, _), Last)).
