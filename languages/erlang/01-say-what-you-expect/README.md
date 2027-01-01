# Aspect 01: Say What You Expect

## What this teaches

In the languages you know, you take a value and then check it. In Erlang, you say what it must look
like. If it does, you have all its parts. If it doesn't, the program stops on that line, and shows
you what it got.

## Why it matters

You've learned to write programs that don't stop: check, catch, log, go on. This aspect is the
first step toward programs that stop at the right moment. A crash at the first wrong value is
useful. A crash three functions later isn't, and a made-up default is the worst of all.

There are no processes yet. This is one program that does one thing after the other, and you can
get used to the language first.

## SICP mapping

Sections 1.1.6 and 1.2.1 for clauses and recursion, 2.2 for lists, and 3.5.3 for exercise 09: a
state can be seen as the sequence of everything that has happened.

## Prerequisites

None. Do the setup in the [module README](../README.md) first.

## Vocabulary introduced

- **Atom**: a name that stands for itself, such as `ok`
- **Tuple**: a fixed number of values, such as `{ok, 8080}`
- **List**: `[a, b, c]`, or `[First | Rest]`
- **Pattern**: a value with holes in it, such as `{ok, Port}`
- **Clause**: one case of a function. **Guard**: what follows `when`
- **Map**: keys and values, such as `#{ann => 31}`
- **Binary**: a row of bytes, such as `<<1, 7, "hi">>`
- **Fun**: a function as a value. **Fold**: go through a list with a fun and a result so far
- `badmatch`, `function_clause`: nothing fit. The two crashes that you'll see most

## Exercises

Each brings at most one new piece of notation, and 08 and 10 bring none.

1. **Equals Is a Claim:** take an order apart
2. **One Clause per Case:** leap years, and the prices of a museum
3. **First and Rest:** there are no loops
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
