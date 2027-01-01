# Aspect 01: Say What You Expect

## What this teaches

You know patterns from Haskell, and terms with holes from Prolog. Erlang's look the same. What's
different is what happens when something doesn't fit: nothing catches it, and no search goes on. The
program stops on that line, and shows you what it got.

## Why it matters

Haskell's compiler tries to prove that nothing unexpected can happen. Erlang assumes that it will. This
aspect is the first step toward programs that stop at the right moment. A crash at the first wrong value is
useful. A crash three functions later isn't, and a made-up default is the worst of all.

There are no processes yet. This is one program that does one thing after the other. Erlang was first
written in Prolog, and still looks like it, so most of the notation is familiar. Watch out for what
looks the same and isn't.

## SICP mapping

Sections 1.1.6 and 1.2.1 for clauses and recursion, 2.2 for lists, and 3.5.3 for exercise 09: a
state can be seen as the sequence of everything that has happened.

## Prerequisites

The three modules before this one. Do the setup in the [module README](../README.md) first.

## Vocabulary introduced

- **Tuple**: a fixed number of values, such as `{ok, 8080}`
- **Map**: keys and values, such as `#{ann => 31}`
- **Binary**: a row of bytes, such as `<<1, 7, "hi">>`
- **Fun**: a function as a value
- `badmatch`, `function_clause`: nothing fit. The two crashes that you'll see most

## Exercises

Each brings at most one new piece of notation, and 08 and 10 bring none.

1. **Equals Is a Claim:** take an order apart
2. **One Clause per Case:** a translation from Prolog, and everyone pays 12
3. **Skip the Comments:** two functions that call each other
4. **Nobody Planned for This:** an entry that nobody has told you about
5. **Missing or Broken:** a program that ran for three days with the wrong password
6. **All or Nothing:** the third payment of a batch is impossible. And now?
7. **Read a Header:** bytes, as they come from a network
8. **After Goodbye:** five events, and many wrong times for them
9. **Change the Past:** one of last year's entries was wrong
10. **Frames:** messages that arrive in pieces

## When you're done

You write down what you expect, and leave out the rest. When you see a crash, you look at the value
in it first. And you've written code that undoes changes, without undoing anything.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "Syntax in functions" and
  "Recursion"
- [Erlang Reference Manual](https://www.erlang.org/doc/system/reference_manual.html): "Patterns" and
  "Bit Syntax Expressions"
- *Structure and Interpretation of Computer Programs*, section 3.5.3
