# Aspect 08: Building a Language — A Tiny Evaluator

## What this teaches

You are going to implement a small Scheme-like language in Clojure. By the end
of this aspect you will have built `eval` and `apply`, environments, and a REPL.
You will understand what was happening under the hood the entire time you were
writing Clojure.

The language you build — call it **Tiny** — supports:

- Whole numbers, strings, booleans
- Variables and `define`
- `if`, `and`, `quote`, `begin`
- `lambda`, and procedures that make procedures
- Primitive procedures (`+`, `-`, `*`, `/`, `=`, `<`, `>`, `not`, ...)
- `let` and `let*`

That is enough to write recursive and higher-order functions, in a language you
wrote yourself.

## Why it matters

Most programmers go their entire careers without writing an interpreter for the
language they write in. SICP's central pedagogical move is that once you have
done this, you understand evaluation and scoping at a level that nothing else
can teach you. Clojure is a good substrate because its data representations are
so close to s-expressions that you can read and write the AST as native Clojure
data.

Haskell and Prolog each come back to interpreters, with types and with holes.

## SICP mapping

Chapter 4.1: the metacircular evaluator, and section 3.2 for the environments.
SICP builds the evaluator in stages: self-evaluating expressions, variables,
special forms, procedures, environments. This aspect follows the same
progression.

## Prerequisites

Aspects 01–07. This is the final aspect for a reason: you need recursion,
higher-order functions, data abstraction, and code as data before you can build
a language.

## Vocabulary introduced

| Term | What it is |
|------|-----------|
| AST | A program as a tree of data. In a Lisp, it's the lists that you type |
| frame | The names of one scope, with their values |
| environment | All the frames that a piece of code can see |
| special form | A form with its own rule for what's evaluated, such as `if` and `quote` |
| primitive procedure | A procedure that's written in the host language |
| closure | A procedure and what it needs to run. Exercise 07 finds out what that is |
| lexical scope | The rule that exercise 09 is about |
| desugaring | Turning one form into simpler ones |

## Exercises

1. **Parse Atom** — tell numbers, strings and names apart
2. **Eval Self-Evaluating** — find the values that mean themselves
3. **Environment Lookup** — look up a name
4. **Extend Env and Define** — make room for new names
5. **If and Quote** — the first forms with rules of their own
6. **Primitive Procedures** — connect Tiny to Clojure, and add `and`
7. **Lambda and Application** — make procedures and call them
8. **Let Desugaring** — `let` and `let*`, without touching the evaluator
9. **Closures and Lexical Scope** — a bug report
10. **Tiny REPL** — wait for the rest of an expression

## When you're done

You can say what `eval` and `apply` do, because you wrote them. You know why a
function keeps the variables around it, and what breaks if it doesn't. You can
add a form to a language, and say whether the evaluator has to change for it.

## Where to go deeper

- SICP 4.1 (the metacircular evaluator)
- Peter Norvig, [(How to Write a (Lisp) Interpreter (in Python))](https://norvig.com/lispy.html)
- Robert Nystrom, [Crafting Interpreters](https://craftinginterpreters.com/)

## Run all tests for this aspect

```bash
clojure -M:test -r 'clojure-course\.building-a-language\..*'
```

Or run a single exercise:

```bash
clojure -M:test -n clojure-course.building-a-language.ex-01-parse-atom-test
```
