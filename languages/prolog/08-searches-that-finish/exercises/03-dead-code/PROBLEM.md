# Exercise 03: Dead Code

## What you're learning

Which functions can you delete? Those that nobody calls, of course. So you could count the callers
of each function, and delete the ones with zero.

But `parse_old` calls `log_old`, and `log_old` calls `parse_old`. Nobody else has called either of
them for years, and each has one caller. (This is the same problem that a reference-counting
garbage collector has with circles.)

What you mean is this: **a function is dead if it can't be reached from the start.** That's a
"not" in front of a search, and it's only true if the search has looked everywhere.

## The problem

Fill in two predicates. The call graph is given.

- `live(App, F)`: F may run. It's the entry point of App, or a live function calls it.
- `dead(App, F)`: F is a function in App, and it isn't live.

## The interface

```prolog
live(+App, ?F)
dead(+App, ?F)
```

## Hints

- Functions call each other in circles. What does `live` need?
- In 04/05, `\+` was only safe if everything is known at that point.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/03`.
