:- use_module(exercise(03/03)).

question("Does [a, b, c] start with [a, b]?", starts_with([a, b, c], [a, b]), yes).
question("What does [a, b] start with?", starts_with([a, b], Start), set(Start, [[], [a], [a, b]])).
question("Does [a, b, c] end with [b, c]?", ends_with([a, b, c], [b, c]), yes).
question("Does [a, b, c] end with [a]?", ends_with([a, b, c], [a]), no).
question("What's the last item of [a, b, c]?", last_item([a, b, c], X), set(X, [c])).
question("Does [] have a last item?", last_item([], _), no).
question("What comes right after b in [a, b, c, b, d]?", neighbors(b, X, [a, b, c, b, d]),
         list(X, [c, d])).
question("Which neighbors are in [a, b, c]?", neighbors(A, B, [a, b, c]), list(A-B, [a-b, b-c])).
