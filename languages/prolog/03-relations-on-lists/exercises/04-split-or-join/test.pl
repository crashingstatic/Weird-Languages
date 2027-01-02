:- use_module(exercise(03/04)).

question("What are the parts of usr local / bin?", fields(Parts, /, [usr, local, /, bin]),
         list(Parts, [[[usr, local], [bin]]])).
question("What if there's no separator?", fields(Parts, /, [usr]), list(Parts, [[[usr]]])).
question("What if a part is empty?", fields(Parts, /, [a, /, /, b]), list(Parts, [[[a], [], [b]]])).
question("What if it starts and ends with a separator?", fields(Parts, /, [/, a, /]),
         list(Parts, [[[], [a], []]])).
question("What are the parts of the empty list?", fields(Parts, /, []), list(Parts, [[[]]])).
question("Which list has the parts usr local and bin?", fields([[usr, local], [bin]], /, List),
         list(List, [[usr, local, /, bin]])).
question("Which list has the parts a, nothing and b?", fields([[a], [], [b]], /, List),
         list(List, [[a, /, /, b]])).
question("Can a part contain the separator?", fields([[a, /], [b]], /, _), no).
question("Which first part is missing?", fields([[First], [b]], /, [a, /, b]), list(First, [a])).
