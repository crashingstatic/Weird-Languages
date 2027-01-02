:- module(a04_cut_that_lies, [verdict/2]).

host(ann).    host(bob).    host(eve).
port(22).     port(80).     port(443).

% rule(Packet, Action): the first rule that matches decides.
rule(packet(_, 443), accept).
rule(packet(eve, _), drop).
rule(packet(ann, 22), accept).
rule(packet(_, 80), accept).
rule(packet(_, _), drop).

% verdict(?Packet, ?Action)
verdict(_Packet, _Action) :- ___.
