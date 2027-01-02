:- use_module(library(clpfd)).
:- use_module(exercise(capstone/7)).
:- use_module(exercise(capstone/examples)).

% minutes(+Settings, +Last, +Trace, ?Notes, -Ts): the times of the events, as early as possible. Notes
% are what Bob has seen for each `now`.
minutes(Settings, Last, Trace, Notes, Ts) :-
    schedule(Settings, Last, play([role(2, 'B', Notes, [])], Trace, [[]], []), Times),
    times(Trace, Ts), once(label(Ts)), once(label(Times)).

% Can the last event be at Last?
until(Settings, Last, Trace, Notes, Ts) :-
    schedule(Settings, Last, play([role(2, 'B', Notes, [])], Trace, [[]], []), Times),
    times(Trace, Ts), last(Ts, Last), once(label(Times)).

times([], []).
times([event(_, T, _)|Trace], [T|Ts]) :- times(Trace, Ts).

% Alice says what time it is, and Bob gets it: T1 is Alice's time, and also what Bob reads.
told(T1, T2, [event(1, T1, send(time(T1))), event(2, T2, recv(time(T1)))], [now(T2)=time(T1)]).

found(Example, Claim, Ts) :-
    example(Example, Protocol), attack(Protocol, Claim, play(_, Trace, _, _)), times(Trace, Ts).

% Three ways to send a key
old_key(protocol([msg('A', 'B', enc('Kab', k('A', 'B')))], [], [leaked(enc('Kab', k('A', 'B')))])).
fresh(protocol([msg('A', 'B', enc(pair(now, 'Kab'), k('A', 'B')))], [], [window(5)])).
% Alice sends the key only after she's got an answer.
late(protocol([msg('A', 'B', 'A'), msg('B', 'A', 'Nb'),
               msg('A', 'B', enc(pair(now, 'Kab'), k('A', 'B')))], [], [window(5)])).
% Bob isn't done when he has the key.
two_parts(protocol([msg('A', 'B', enc(pair(now, 'Kab'), k('A', 'B'))), msg('A', 'B', enc('A', 'Kab'))],
                   [], [window(5)])).
no_window(protocol([msg('A', 'B', enc(pair(now, 'Kab'), k('A', 'B')))], [], [])).

question("When is everything if nothing takes any time?",
         ( told(T1, T2, Trace, Notes), minutes([], 60, Trace, Notes, Ts) ), bag(Ts, [[0, 0]])).
question("What's the longest that Bob waits, if the window is 5?",
         ( between(0, 60, Last), told(0, T2, Trace, Notes), until([window(5)], Last, Trace, Notes, _) ),
         set(Last, [0, 1, 2, 3, 4, 5])).
question("And without a window?",
         ( between(0, 9, Last), told(0, T2, Trace, Notes), until([], Last, Trace, Notes, _) ),
         set(Last, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9])).
question("Can an event be earlier than the one before it?",
         minutes([], 60, [event(1, 7, send(alice)), event(2, 6, recv(alice))], [], _), no).
question("Does Bob accept a time in the future?",
         minutes([], 60, [event(2, 3, recv(time(4)))], [now(3)=time(4)], _), no).
question("What if Eve makes up the time?",
         minutes([window(5)], 60, [event(2, 9, recv(time(X)))], [now(9)=time(X)], _),
         bag(X, [4])).
question("When does what happen in the attack on frog.txt?", found(frog, recent('Kab', 'B', 10), Ts),
         first(Ts, [0, 0, 0, 1, 1, 6, 6, 11])).
question("What if the server only answers twice?", found('frog-two-servers', recent('Kab', 'B', 10), _),
         no).
question("Can Bob be made to accept a key that's too old?",
         ( fresh(Protocol), attack(Protocol, recent('Kab', 'B', 10), _) ), no).
question("And one that's 4 minutes old, if he only wants it to be 3?",
         ( fresh(Protocol), attack(Protocol, recent('Kab', 'B', 3), play(_, Trace, _, _)), times(Trace, Ts) ),
         first(Ts, [0, 4])).
question("What if there's no window?",
         ( no_window(Protocol), attack(Protocol, recent('Kab', 'B', 10), play(_, Trace, _, _)),
           times(Trace, Ts) ),
         first(Ts, [0, 11])).
question("Does it matter that Alice was there long before she made the key?",
         ( late(Protocol), attack(Protocol, recent('Kab', 'B', 10), _) ), no).
question("What if Bob isn't done when he has the key?",
         ( two_parts(Protocol), attack(Protocol, recent('Kab', 'B', 10), play(_, Trace, _, _)),
           times(Trace, Ts) ),
         first(Ts, [0, 0, 0, 11])).
question("When can Bob get a key that has leaked before?",
         ( old_key(Protocol), attack(Protocol, recent('Kab', 'B', 10), play(_, Trace, _, _)),
           last(Trace, event(2, T, recv(enc(n('Kab', old), _)))) ),
         first(T, 11)).
question("Does it still find what milestones 5 and 6 found?",
         ( member(Claim, [secret('Nb', 'B'), trusts('B', 'A', 'Nb'), trusts('A', 'B', 'Na')]),
           once(found(ns, Claim, Ts)) ),
         bag(Claim-Ts, [secret('Nb', 'B')-[0, 0, 0, 0, 0], trusts('B', 'A', 'Nb')-[0, 0, 0, 0, 0, 0]])).
