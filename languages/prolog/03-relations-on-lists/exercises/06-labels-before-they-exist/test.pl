:- use_module(exercise(03/06)).

question("What is the code for the loop above?",
         assemble([none-jump_if_zero(end), top-add(1), none-jump(top), end-nop], Code),
         list(Code, [[jump_if_zero(3), add(1), jump(1), nop]])).
question("What is the code for a jump to itself?", assemble([here-jump(here)], Code),
         list(Code, [[jump(0)]])).
question("Is there code for a jump to nowhere?", assemble([none-jump(nowhere), none-nop], _), no).
question("Can you jump to a line that's called none?", assemble([none-jump(none), none-nop], _),
         no).
question("Which program has the code jump(2), nop, nop?", assemble(Program, [jump(2), nop, nop]),
         list(Program, [[_-jump(End), _-nop, End-nop]])).
question("Do two jumps to the same line get the same label?",
         assemble(Program, [jump(1), nop, jump_if_zero(1)]),
         list(Program, [[_-jump(L), L-nop, _-jump_if_zero(L)]])).
question("Is there a program with two lines that jumps to line 9?", assemble(_, [jump(9), nop]),
         no).
question("Which label is missing?", assemble([none-jump(X), none-nop, end-nop], [jump(2)|_]),
         list(X, [end])).
