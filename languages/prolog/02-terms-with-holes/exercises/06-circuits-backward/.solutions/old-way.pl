:- module(a02_circuits_backward, [and_gate/3, or_gate/3, xor_gate/3, full_adder/5, add/3]).

% The old way: a simulator. Each gate calculates its output from its inputs.
and_gate(A, B, Out) :- Out is A /\ B.

or_gate(A, B, Out) :- Out is A \/ B.

xor_gate(A, B, Out) :- Out is A xor B.

full_adder(A, B, CarryIn, Sum, CarryOut) :-
    xor_gate(A, B, X),
    xor_gate(X, CarryIn, Sum),
    and_gate(A, B, Both),
    and_gate(X, CarryIn, Passed),
    or_gate(Both, Passed, CarryOut).

add(bits(A1, A0), bits(B1, B0), bits(Carry, S1, S0)) :-
    full_adder(A0, B0, 0, S0, Middle),
    full_adder(A1, B1, Middle, S1, Carry).
