# Aspect 07: Macros and Code-as-Data

## What this teaches

Code is data. A Clojure program is a tree of lists, vectors, maps, symbols, and
literals. **Macros** are functions that take that tree and return a new tree,
which then gets evaluated. The macro system lets you extend the language itself.

It is also dangerous and overused. The most important lesson is **when not to
write a macro.**

## Why it matters

C's preprocessor rewrites text, and Rust's macros rewrite tokens. Here a program
is made of the lists, vectors and symbols that you've used since aspect 02, and a
macro is a function on them.

That makes macros easy to write, and the temptation to use them for things that
functions can do is overwhelming. Resisting it is the actual lesson.

In the Haskell module, `unless` is an ordinary function. Exercise 02 shows why it
can't be one here.

## SICP mapping

Chapter 4 (metalinguistic abstraction, framing). The evaluator aspect (08)
completes the SICP Chapter 4 arc.

## Prerequisites

Aspects 01–06.

## Vocabulary introduced

| Term | What it is |
|------|-----------|
| `quote` / `'` | Prevents evaluation — returns the form as data |
| syntax-quote / `` ` `` | Like quote but namespace-qualifies symbols |
| `unquote` / `~` | Inside syntax-quote, evaluates the form |
| `unquote-splicing` / `~@` | Evaluates and splices a sequence into the parent |
| `defmacro` | Defines a macro — a compile-time function on code |
| `gensym` | Makes a symbol that nobody else has |
| `macroexpand` / `macroexpand-1` | Shows what a macro expands to |
| `clojure.walk/macroexpand-all` | The same, for everything inside as well |
| dynamic var | A global name whose value a thread can replace for a while |
| `binding` | Replaces the value of a dynamic var while its body runs |

## Exercises

1. **Quote and Unquote** — build code from templates
2. **Unless Macro** — an `if` the other way round
3. **When Positive** — give the caller a name
4. **When-Not from Scratch** — keep the decision out of the macro
5. **Infix Macro** — arithmetic with precedence
6. **With Timing** — measure time without taking names
7. **Cond Thread** — pass a value through some steps
8. **Log Context** — a context that follows the call
9. **State Machine DSL** — a table that's checked first
10. **When Not to Write a Macro** — show what a macro breaks

## When you're done

You should be able to:

- Read and write syntax-quoted templates with `~` and `~@`.
- Write small control-flow macros whose parts run once, or not at all.
- Write macros that don't touch their caller's names.
- Keep a macro thin: a function decides, and the macro only hands the code over.
- Articulate when a function is better than a macro.

## Where to go deeper

- SICP Chapter 4 (metalinguistic abstraction)
- Clojure Reference: [Macros](https://clojure.org/reference/macros)
- Clojure Reference: [Reader](https://clojure.org/reference/reader)

## Run all tests for this aspect

```bash
clojure -M:test -r 'clojure-course\.macros-and-code-as-data\..*'
```

Or run a single exercise:

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote-test
```
