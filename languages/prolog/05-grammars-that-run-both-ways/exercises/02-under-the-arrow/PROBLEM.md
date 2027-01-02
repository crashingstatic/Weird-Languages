# Exercise 02: Under the Arrow

## What you're learning

In exercise 06/08 of the Haskell module, a parser was a function. It got a text, and returned what
the text means, together with the part that it hadn't read:

```haskell
newtype Parser a = Parser {runParser :: String -> Maybe (a, String)}
```

Prolog has no functions. And `-->` isn't a parser library, either. When a file is loaded, each of
these rules is rewritten into an ordinary one, with **two more arguments**. So
`animal --> [the, cat].` becomes this:

```prolog
animal([the, cat|Rest], Rest).
```

What are the two? And what happens if a rule has more than one piece?

`phrase(animal, Words)` just asks `animal(Words, [])`.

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
grammar.

## The interface

```prolog
animal(?Words, ?Rest)
animals(?Words, ?Rest)
sentence(?Words, ?Rest)
```

## Hints

- Where have you seen such a pair in aspect 03?
- If you're stuck, ask `listing(greeting)` in `./ask 05/01`. It shows what Prolog has made of your
  own grammar.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/02`.
