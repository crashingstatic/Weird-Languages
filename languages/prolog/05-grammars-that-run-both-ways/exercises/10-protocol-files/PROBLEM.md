# Exercise 10: Protocol Files

## What you're learning

Now for whole files. A user of your tool will write these by hand, so some of them will have
mistakes. A grammar says "no" to a wrong text, and that's all it says. Where the mistake is, you
need to ask yourself.

**A good question is smaller than the whole file.** You have a relation that says how a list and
its parts belong together. And you have a grammar that can judge a part.

## The problem

A protocol file looks like this:

```
# Needham-Schroeder, 1978
A -> B: {Na, A}pk(B)
B -> A: {Na, Nb}pk(A)
A -> B: {Nb}pk(B)

secret Nb of B
B trusts A on Nb
```

| Line | Meaning |
|------|---------|
| `A -> B: M` | the step `msg('A', 'B', M)` |
| `secret N of R` | the claim `secret('N', 'R')`: only the right people learn N, if R did everything right |
| `R trusts P on N` | the claim `trusts('R', 'P', 'N')`: when R is done, P has really taken part, with the same N |
| `# ...`, or an empty line | nothing |

Write `protocol(Text, Result)`. Text is a list of codes. Result is one of these:

- `ok(Steps, Claims)`: the steps and the claims, each in the order of the file.
- `mistake(Line)`: Line is the number of the first line that's wrong. The first line of a file is
  1.

## The interface

```prolog
protocol(+Text, -Result)
```

`message` and `name` come from 05/09, and `fields` from 03/04. If one of your own isn't working
yet, use `./check --use-solutions 05/10`.

## Hints

- The code of the end of a line is `0'\n`.
- `nth1(N, List, X)` from the library: X is the item number N, and the first one is 1.
- `findall` can go through the lines, and collect only what fits.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/10`.

## After it passes

The grammar only knows lines. That a file is made of lines, and that the first wrong one matters,
is said somewhere else, in two short sentences.

[.solutions/old-way.pl](.solutions/old-way.pl) gives the whole text to one grammar. It reads every
correct file. For a wrong one it can only say "syntax error", because by the time a grammar gives
up, it has also given up on everything that it knew about where it was. You've probably used tools
like that.
