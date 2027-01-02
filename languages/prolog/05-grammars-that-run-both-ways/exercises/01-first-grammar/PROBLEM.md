# Exercise 01: A First Grammar

## What you're learning

Prolog has its own notation for grammars. Read `-->` as "consists of":

```prolog
greeting --> [hello], person.
person --> [ann].
person --> [bob].
```

A greeting consists of the word `hello` and a person. Words are in brackets, and everything else
is the name of another rule. To use a grammar, ask `phrase(greeting, [hello, ann])`.

A rule can have arguments. They're the usual place for **what the text means**. Here, the meaning
of the word `ann` is the person `ann`, and the word order is nobody's business but the grammar's:

```prolog
greeting(hi(Who)) --> [hello], person(Who).
```

## The problem

Complete the grammar. It should have these greetings, for every person and every time of day:

| Words | Meaning |
|-------|---------|
| hello ann | `hi(ann)` |
| good morning bob | `good(morning, bob)` |
| good evening all of you | `good(evening, everyone)` |

There are two times of day, and nine greetings altogether.

Then ask it four things in `./ask 05/01`: what `[hello, bob]` means, how to say
`good(evening, ann)`, how to finish `[good, evening | Rest]`, and what *all* the greetings are. Your
parser from the Haskell module could answer the first. You didn't write a program for the other
three.

## The interface

```prolog
greeting(?Meaning)      % a grammar rule. Use it with phrase(greeting(Meaning), Words).
```

## Hints

- Search for: Prolog DCG, phrase/2.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/01`.
