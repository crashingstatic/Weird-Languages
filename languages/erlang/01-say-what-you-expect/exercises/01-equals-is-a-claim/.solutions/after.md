In Prolog, `send_to` is one fact, and you could also ask it which order this one was made from. Here,
only the left side of a claim has holes. So you take the order apart in one line, and build the new
one in the next. That's one direction, and you've chosen it.

Did you put Name into the first line? It already has a value, so it isn't a hole any more, but a
demand. In `must_be`, that's what you want.

None of the four has an `else`. An unpaid order doesn't fit {paid, How}, and the program stops
there, with the order in the message. In Prolog, the search would go on, and you'd see "false" at
the end. Here, the next line never sees a wrong value.
