:- module(a04_cut_that_lies, [verdict/2]).

host(ann).    host(bob).    host(eve).
port(22).     port(80).     port(443).

% rule(Packet, Action): the first rule that matches decides.
rule(packet(_, 443), accept).
rule(packet(eve, _), drop).
rule(packet(ann, 22), accept).
rule(packet(_, 80), accept).
rule(packet(_, _), drop).

% `once` sees a packet without holes, and an action that's still open. So the choice depends on
% the packet and on nothing else. Only then do we compare the action with what was asked.

% verdict(?Packet, ?Action)
verdict(packet(From, Port), Action) :-
    host(From), port(Port),
    once(rule(packet(From, Port), Decision)),
    Action = Decision.
