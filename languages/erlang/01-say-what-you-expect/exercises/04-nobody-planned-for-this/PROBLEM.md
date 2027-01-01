# Exercise 04: Nobody Planned for This

## What you're learning

Every program meets a value that nobody has thought of. In this exercise you decide what yours does
then.

## Notation

Nothing new, except for how to read a crash. This is exercise 03 in `./ask`, with an atom instead
of a list:

```
1> squeeze(off).
** exception error: no function clause matching
                    first_and_rest:squeeze(off) (starter.erl:5)
```

It says what was wrong, which call it was, with its arguments, and the line where the function
starts.

## The problem

A bank account is a list of entries, oldest first. Amounts are whole numbers above 0.

```erlang
balance([{in, 100}, {out, 30}])   % 70
```

There are two kinds of entries, and nobody has told you about any others. But one day, someone will
add a third one, and forget about your function.

You won't be there, and you can't know what the new entry means. Still, one thing must be certain:
**nobody ever sees a wrong balance.** And whoever looks into it must find out quickly which entry it
was.

Before you start, guess how much code that takes.

## The interface

```erlang
balance(Entries)   % what's in the account. It may be below 0
```

Search for: `function_clause`.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/04`.
