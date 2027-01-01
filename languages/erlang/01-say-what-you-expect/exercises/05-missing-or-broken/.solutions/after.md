`missing` is now a promise: I've looked at every pair, and it isn't there. So the clause that skips
an entry says {_, _}, and not _. Whatever isn't a pair stops the program.

In Haskell, `find` would return a `Maybe`, and the compiler would make every caller deal with a
missing value. That's stronger than {ok, Value}, which a caller can forget. But it only helps with
what somebody expected. To think about: which type would have told you about the broken disk?

The library's own `lists:keyfind` silently skips everything that isn't a tuple.
