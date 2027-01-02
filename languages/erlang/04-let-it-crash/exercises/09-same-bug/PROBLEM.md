# Exercise 09: Same Bug

## What you're learning

A process that crashes says why, and where it was. So far, you've thrown most of that away. Here you
read it.

## Notation

`try` catches a crash in the process where it happens:

```erlang
try list_to_integer(Text) of
    Number -> {ok, Number}
catch
    _:Reason:Stack -> {Reason, Stack}
end
```

Between `try` and `of` is what may crash. The `_` is the class of the crash: `error`, `exit` or
`throw`. `Stack` lists the calls that weren't finished, the innermost first. This is from a program that
reads a thermometer:

```erlang
{badarg, [{erlang, list_to_integer, ["warm"], [...]},
          {weather, degrees, 1, [{file, "weather.erl"}, {line, 12}]},
          {weather, today, 1, [{file, "weather.erl"}, {line, 5}]}]}
```

Each call has a module, a function, its arguments or only how many, and a list that may say where in the
file it was. A pair of a reason and a stack is a **report** from here on. You know it from `'DOWN'`.

## The problem

Overnight, the program of an online shop crashed 1,000 times. Nobody can read 1,000 reports, and
nobody has to, because there are only a few bugs. Two reports belong to the same bug if **the same line
of the shop's program needs a repair.**

In `./ask 04/09`, `reports()` is the whole night. Look at a few, and find out what they have in common:

```
1> [A, B, C | _] = reports().
2> A.
```

Some of the bugs look alike and aren't the same. Some reports look different and have the same bug.

You'll need `bug` again in the exercises about programs that run for years.

## The interface

```erlang
bug({Reason, Stack})  % any term: the same one for the same bug, and another one for another bug
groups(Reports)       % lists of reports with the same bug, the longest first
```

`Stack` may be empty, if nobody knows where it was.

Search for: error grouping, stack trace fingerprint, `code:which`.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/09`.
