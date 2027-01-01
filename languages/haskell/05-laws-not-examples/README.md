# Aspect 05: Laws, Not Examples

## What this teaches

You'll state what must be true for *every* input, and let the computer look for one that
breaks it. Then you'll learn what makes this work in practice: laws that catch real bugs,
random data that's worth testing with, and counterexamples small enough to read.

The exercises turn testing around. Your answer is a law, and the tests check whether it
accepts correct code and catches broken code.

## Why it matters

If you've used a fuzzer, you know most of this already. A fuzzer finds crashes. A law also
finds wrong answers, because it says what a right one is.

Purity is what makes it practical. A failing input fails every time, there's nothing to
reset between runs, and a sequence of operations is a list that can be cut shorter.

The tools you test here are the ones the capstone depends on, and the random programs from
exercise 09 test everything you build from now on.

## SICP mapping

None. SICP argues about programs with equations, as in the substitution model of 1.1.5.
Here you write such equations down and run them.

## Prerequisites

Aspects 01 to 04.

## Vocabulary introduced

- **Law**, or property: something that must be true for every input
- `quickCheck`, `sample`: look for a counterexample, and show some random values
- **Counterexample**, **shrinking**, `shrink`: an input that breaks a law, and making it
  smaller
- `Property`, `==>`: a law, and one that speaks about some inputs only
- `Arbitrary`, `arbitrary`: types that have random values
- `Gen`, `forAll`, `choose`, `elements`, `oneof`, `listOf`: recipes for random values
- `<$>`, `<*>`, `pure`, for recipes only: build a value from several random parts
- `classify`: see what kind of inputs you're testing with
- **Model-based testing**: compare with a version that's too simple to be wrong

## Exercises

1. **Your First Law:** two laws about run-length encoding, and what each one misses
2. **Read the Counterexample:** a law that isn't true
3. **Laws About Combining:** what every `Monoid` promises, and what it doesn't
4. **Catch the Bad Sort:** a law that no broken sort can get past
5. **Check Any Monoid:** one set of laws for every type, and a type that breaks them
6. **Generate Valid Data:** random search trees that are worth testing with
7. **Shrink Well:** turn a page of expression into `0 - 1`
8. **Break the Cache:** find a bug that takes five steps in the right order
9. **Random Programs:** programs that make sense and get somewhere
10. **Trust Your Tools:** laws for the parts that the capstone relies on

## When you're done

When you write a function, you ask what's always true of it. You check your generators before
you trust them, and you try to break your laws as well as your code.

## Where to go deeper

- "QuickCheck: A Lightweight Tool for Random Testing of Haskell Programs" (Claessen and
  Hughes, 2000): the original paper, and still a good read
- "How to Specify It!" (Hughes, 2020): how to come up with laws, using search trees
- "Finding and Understanding Bugs in C Compilers" (Yang et al., 2011): the Csmith paper
- The same idea elsewhere: Hypothesis for Python, `proptest` for Rust, `fast-check` for
  TypeScript, and `test.check` for Clojure
