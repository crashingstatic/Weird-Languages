:- use_module(exercise(02/06)).

question("What do 1 and 1 give?", ( and_gate(1, 1, A), or_gate(1, 1, O), xor_gate(1, 1, X) ),
         first([A, O, X], [1, 1, 0])).
question("What do 0 and 1 give?", ( and_gate(0, 1, A), or_gate(0, 1, O), xor_gate(0, 1, X) ),
         first([A, O, X], [0, 1, 1])).
question("What is 1 + 1, with a carry?", full_adder(1, 1, 1, Sum, Carry), set(Sum-Carry, [1-1])).
question("What is 3 + 2?", add(bits(1, 1), bits(1, 0), Sum), set(Sum, [bits(1, 0, 1)])).
question("What is 3 + 1?", add(bits(1, 1), bits(0, 1), Sum), set(Sum, [bits(1, 0, 0)])).
question("Which inputs of an OR gate give 1?", or_gate(A, B, 1), set(A-B, [0-1, 1-0, 1-1])).
question("What must be added to 1 to get 3?", add(bits(0, 1), B, bits(0, 1, 1)),
         set(B, [bits(1, 0)])).
question("What must be added to 3 to get 2?", add(bits(1, 1), _, bits(0, 1, 0)), no).
question("Which numbers add up to 5?", add(A, B, bits(1, 0, 1)),
         set(A+B, [bits(1, 0)+bits(1, 1), bits(1, 1)+bits(1, 0)])).
