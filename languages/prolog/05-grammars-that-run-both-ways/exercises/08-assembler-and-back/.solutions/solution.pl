:- module(a05_assembler_and_back, [program//1, starting_at/3, hides/2]).

program([]) --> [].
program([I|Is]) --> instruction(I), program(Is).

% The table from the manual, and nothing else.
instruction(nop) --> [0x90].
instruction(ret) --> [0xC3].
instruction(jump(N)) --> [0xEB, N].
instruction(mov(al, N)) --> [0xB0, N].
instruction(add(al, N)) --> [0x04, N].
instruction(mov(eax, [A, B, C, D])) --> [0xB8, A, B, C, D].

% starting_at(+Offset, ?Bytes, ?Instructions)
starting_at(Offset, Bytes, Instructions) :-
    length(Skipped, Offset),
    append(Skipped, Rest, Bytes),
    phrase(program(Instructions), Rest).

% hides(?Program, +Hidden): Hidden is known, so it says how many bytes there are. The other way
% around, Prolog would go on to longer and longer programs.
hides(Program, Hidden) :- starting_at(1, Bytes, Hidden), phrase(program(Program), Bytes).
