# Exercise 02: Under the Arrow

## What you're learning

`-->` isn't a parser library. When a file is loaded, Prolog rewrites each of these rules into an
ordinary one, with two more arguments: **the words before it, and the words that are left after
it.**

```prolog
person --> [ann].             person([ann|Rest], Rest).

greeting --> hi, person.      greeting(Words, Rest) :-
                                  hi(Words, Words1),
                                  person(Words1, Rest).
```

You've seen this pair of arguments before. It's the list with a hole from 03/07: a rule describes
the piece between the two. No piece is ever copied or joined, and that's why grammars are fast.

`phrase(greeting, Words)` just asks `greeting(Words, [])`: nothing may be left at the end.

## The problem

Here's a small grammar. Write it without `-->`, by filling in the rules in the starter.

```prolog
animal --> [the, cat].
animal --> [the, dog].

animals --> animal.
animals --> animal, [and], animals.

sentence --> animals, [sleep].
```

When you're done, ask `phrase(sentence, Words)` in `./ask 05/02`. It works, because this *is* the
grammar. Then ask `listing(greeting)` in `./ask 05/01`, and compare that with what you wrote here.

## The interface

```prolog
animal(?Words, ?Rest)
animals(?Words, ?Rest)
sentence(?Words, ?Rest)
```

## Hints

- Words in the middle of a rule can be taken off with `=`: `Words1 = [and|Words2]`.
- Give each point between two pieces a name: before the first, between the first and the second,
  and so on.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/02`.
