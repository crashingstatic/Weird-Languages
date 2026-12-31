:- use_module(exercise(05/08)).

question("Which program is B0 05 04 01 C3?", phrase(program(Is), [0xB0, 5, 4, 1, 0xC3]),
         bag(Is, [[mov(al, 5), add(al, 1), ret]])).
question("Is FF a program?", phrase(program(_), [0xFF]), no).
question("Is a jump without its number a program?", phrase(program(_), [0x90, 0xEB]), no).
question("Which program is B8 B0 07 90 90 C3?",
         starting_at(0, [0xB8, 0xB0, 7, 0x90, 0x90, 0xC3], Is),
         bag(Is, [[mov(eax, [176, 7, 144, 144]), ret]])).
question("What does it do if you start at byte 1?",
         starting_at(1, [0xB8, 0xB0, 7, 0x90, 0x90, 0xC3], Is),
         bag(Is, [[mov(al, 7), nop, nop, ret]])).
question("Which bytes are add 1 to al, then return?", phrase(program([add(al, 1), ret]), Bytes),
         bag(Bytes, [[4, 1, 195]])).
question("Which bytes in eax hide mov(al, 5), jump(1), ret?",
         ( phrase(program([mov(eax, Four), ret]), Bytes),
           starting_at(1, Bytes, [mov(al, 5), jump(1), ret]) ),
         bag(Four, [[176, 5, 235, 1]])).
question("Which programs have two bytes, and end with ret?",
         ( Bytes = [_, 0xC3], phrase(program(Is), Bytes) ),
         set(Is, [[nop, ret], [ret, ret], [jump(195)], [mov(al, 195)], [add(al, 195)]])).
