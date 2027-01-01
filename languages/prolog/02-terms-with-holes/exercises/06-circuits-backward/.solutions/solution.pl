:- module(a02_circuits_backward, [and_gate/3, or_gate/3, xor_gate/3, full_adder/5, add/3]).

% A gate is a table. A table has no direction, and a calculation does.
and_gate(0, 0, 0).
and_gate(0, 1, 0).
and_gate(1, 0, 0).
and_gate(1, 1, 1).

or_gate(0, 0, 0).
or_gate(0, 1, 1).
or_gate(1, 0, 1).
or_gate(1, 1, 1).

xor_gate(0, 0, 0).
xor_gate(0, 1, 1).
xor_gate(1, 0, 1).
xor_gate(1, 1, 0).

% Every wire is a variable that appears in two places, so the circuit diagram is already a program.
% The order of the gates doesn't change the answers.

% full_adder(?A, ?B, ?CarryIn, ?Sum, ?CarryOut)
full_adder(A, B, CarryIn, Sum, CarryOut) :-
    xor_gate(A, B, X),
    xor_gate(X, CarryIn, Sum),
    and_gate(A, B, Both),
    and_gate(X, CarryIn, Passed),
    or_gate(Both, Passed, CarryOut).

% add(?A, ?B, ?Sum): A and B are bits(High, Low), and Sum is bits(Carry, High, Low).
add(bits(A1, A0), bits(B1, B0), bits(Carry, S1, S0)) :-
    full_adder(A0, B0, 0, S0, Middle),
    full_adder(A1, B1, Middle, S1, Carry).
