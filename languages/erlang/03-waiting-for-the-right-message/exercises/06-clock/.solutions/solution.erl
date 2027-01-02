-module(clock).
-export([start/0, now/1, remind/3, cancel/2, pass/2]).

%% A new clock, which shows 0. It's a process that remembers a number and a list.
start() -> spawn(fun() -> clock(0, []) end).

now(Clock) -> ask(Clock, now).
remind(Clock, Ms, Message) -> ask(Clock, {remind, Ms, Message}).
cancel(Clock, Reference) -> ask(Clock, {cancel, Reference}).
pass(Clock, Ms) -> ask(Clock, {pass, Ms}).

ask(Clock, Question) ->
    Ref = make_ref(),
    Clock ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

%% Nothing here measures anything. It's later because somebody said so.
%% A reminder is {When, Reference, Who, Message}, and the earliest is the first in the list.
clock(Now, Reminders) ->
    receive
        {From, Ref, now} ->
            From ! {Ref, Now},
            clock(Now, Reminders);
        {From, Ref, {remind, Ms, Message}} ->
            From ! {Ref, Ref},
            clock(Now, lists:keysort(1, Reminders ++ [{Now + Ms, Ref, From, Message}]));
        {From, Ref, {cancel, Reference}} ->
            From ! {Ref, ok},
            clock(Now, lists:keydelete(Reference, 2, Reminders));
        {From, Ref, {pass, Ms}} ->
            {Due, Later} = lists:splitwith(fun({When, _, _, _}) -> When =< Now + Ms end, Reminders),
            [Who ! Message || {_, _, Who, Message} <- Due],
            From ! {Ref, ok},
            clock(Now + Ms, Later)
    end.
