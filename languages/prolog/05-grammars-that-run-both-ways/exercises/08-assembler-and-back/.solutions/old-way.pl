:- module(a05_assembler_and_back, [program//1, starting_at/3, hides/2]).

% The old way: look at the byte, and decide.
program(Is, Bytes, Rest) :-
    (   Bytes == [] -> Is = [], Rest = []
    ;   decode(Bytes, I, Bytes1), Is = [I|Is1], program(Is1, Bytes1, Rest) ).

decode([Byte|Bytes], I, Rest) :-
    (   Byte == 0x90 -> I = nop, Rest = Bytes
    ;   Byte == 0xC3 -> I = ret, Rest = Bytes
    ;   Byte == 0xEB -> Bytes = [N|Rest], I = jump(N)
    ;   Byte == 0xB0 -> Bytes = [N|Rest], I = mov(al, N)
    ;   Byte == 0x04 -> Bytes = [N|Rest], I = add(al, N)
    ;   Byte == 0xB8 -> Bytes = [A, B, C, D|Rest], I = mov(eax, [A, B, C, D]) ).

starting_at(Offset, Bytes, Instructions) :-
    length(Skipped, Offset), append(Skipped, Rest, Bytes), phrase(program(Instructions), Rest).

hides(Program, Hidden) :- starting_at(1, Bytes, Hidden), phrase(program(Program), Bytes).
