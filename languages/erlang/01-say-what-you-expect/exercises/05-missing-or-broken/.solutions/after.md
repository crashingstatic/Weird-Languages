`missing` is now a promise: I've looked at every pair, and it isn't there. So the clause that skips
an entry says {_, _}, and not _. Whatever isn't a pair stops the program.

Haskell's `Maybe` made every caller deal with a missing value. That's stronger than {ok, Value}, which
a caller can forget. But it only helps with what somebody expected. To think about: which type would
have told you about the broken disk?

At the other end is Clojure, where `(get 42 :password)` is `nil`. Erlang isn't always strict, either:
`lists:keyfind` silently skips everything that isn't a tuple.
