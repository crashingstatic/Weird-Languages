A visit is in one of four states, and each has only the data that makes sense in it. In the lobby
there's no room, so nobody can say anything there, not even by mistake. There are five arrows, and
five clauses. Whatever you didn't write down can't happen.

Three fields that are checked everywhere have more combinations than a visit has states. Each
event has to ask about all of them, and it only takes one that doesn't.

In Haskell, you made types for the states of a connection (02/04) and of a door (08/03), and a wrong
step didn't even compile. But these events come from someone else's program, and no compiler knows
that one. To think about: when you find out at run time, what do you want to happen?

In the next aspect, the events don't come as a list, but one at a time, as messages. The function
with the states stays the same.
