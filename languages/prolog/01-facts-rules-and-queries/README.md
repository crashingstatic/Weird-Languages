# Aspect 01: Facts, Rules and Queries

## What this teaches

A Prolog program is a list of things that are true. You don't call it. You ask it something, and
wherever your question has a hole, it answers with everything that fits. One definition answers
many questions, because nothing in it says which part is the input.

The Datalog engine from your Clojure capstone worked like that, too. But it always finished, gave
each answer once, and could only repeat values that were in the facts. Watch what Prolog does
instead.

## Why it matters

This is the whole language in miniature, limits included. By the end of these ten exercises
you'll have written a rule that says which machines an intruder can take over, and asked it a
question that you didn't write it for.

You'll also meet the price. A rule can be true, and still run forever.

## SICP mapping

Section 4.4.1, "Deductive Information Retrieval". SICP builds a small query language on top of
Scheme, and asks it about a company. You built one on top of Clojure. In Prolog, that language is
all there is.

## Prerequisites

The Clojure and Haskell modules. Do the setup in the [module README](../README.md) first.

## Vocabulary introduced

- **Fact**: something that's true, such as `teaches(ada, logic).`
- **Rule**: `head :- body.` The head is true if the body is.
- **Query**: a question. The answers fill in its variables.
- **Predicate**: all facts and rules with the same name and number of arguments. `teaches/2` has
  two.
- **Atom**: a name such as `ada`. It starts with a small letter, or it's in single quotes.
- **Variable**: a hole. It starts with a capital letter. `_` is a hole that you don't care about,
  and every `_` is a different one.
- **Compound term**: a name with parts, such as `stop(madrid, direct)`
- `,` means "and". A second rule for the same predicate means "or".
- `dif(X, Y)`: X and Y are different, even if you don't know them yet
- `\+ Goal`: there's no answer to Goal

## Exercises

1. **First Facts:** who teaches what, asked from every side
2. **First Rule:** conditions that share a variable
3. **Either Way:** a second rule for the same predicate
4. **Who Can Read It?:** three questions about file permissions, and one rule
5. **Shared Birthdays:** pairs of *different* people
6. **Reachable:** any number of flights, and how you got there
7. **Order Matters:** rules that are true and never finish
8. **Org Chart:** you design the facts
9. **Nobody Checks Names:** find the misspelled names that Prolog accepts without a word
10. **Attack Paths:** what falls if the printer does?

## When you're done

When you read a problem, you ask what's true about it, and not what to do first. You know what
`./ask` is for. You also know that a missing answer can mean three things: it's false, you
misspelled something, or Prolog is still looking.

## Where to go deeper

- *Structure and Interpretation of Computer Programs*, section 4.4
- *The Power of Prolog* (Triska), free online: "Basic Concepts" and "Reading Prolog Programs"
- "Predicate Logic as Programming Language" (Kowalski, 1974): where the idea comes from
