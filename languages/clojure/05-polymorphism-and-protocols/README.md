# Aspect 05: Polymorphism and Protocols

## What this teaches

Polymorphism in Clojure comes in two flavors:

- **Multimethods** — dispatch on any function of the arguments. Totally
  flexible, slightly slower. You choose the dispatch function; methods are
  installed for specific dispatch values.
- **Protocols** — dispatch on the type of the first argument, and nothing else.
  Any type can join later, also one that you didn't write. Fast, and the usual
  choice.

They solve different problems. Sometimes you need to dispatch on a keyword tag
in your data. Sometimes you need to dispatch on the Java type. Sometimes you
need to dispatch on *two* argument types at once. Clojure separates the
*choice of dispatch axis* from the *implementation* — most OOP languages can't.
C++ and Java choose by the type of the object before the dot, and the class has
to say so itself.

## Why it matters

A Java programmer's reflex is "make a class hierarchy." A Clojure programmer's
reflex is "what's the actual dispatch axis?" This aspect trains that reflex.

Exercise 08 asks which is cheaper, a new type or a new operation. Haskell, the
next module, answers that question differently.

## SICP mapping

Chapters 2.4–2.5: generic operations, tagged data, dispatch on type,
data-directed programming, coercion.

## Prerequisites

Aspects 01–04.

## Vocabulary introduced

| Term | What it is |
|------|-----------|
| `defmulti` | Declares a multimethod with a dispatch function |
| `defmethod` | Installs an implementation for a specific dispatch value |
| `derive` / `isa?` | Ad-hoc hierarchy — lets dispatch values inherit from parents |
| `defprotocol` | Declares a named set of polymorphic functions |
| `defrecord` | Defines a named type (Java class) with protocol implementations |
| `extend-protocol` | Extends a protocol to types defined elsewhere |
| `extend-type` | The same for one type and several protocols. No exercise needs it |
| `reify` | Creates a one-off anonymous object implementing protocols |

## Exercises

1. **Multimethod Shape Area** — tell a multimethod what to look at
2. **Defining a Protocol** — greet types that you didn't write
3. **Records Implementing Protocols** — take the name out of a record
4. **Shape Protocol** — build shapes without naming a type
5. **Animal Multimethods with Hierarchies** — let species share behavior, with exceptions
6. **When to Use Which** — two designs, and a new requirement
7. **Expression Evaluator via Multimethods** — evaluate and print arithmetic that's data
8. **Tree Visitor** — extend a library that you can't edit
9. **Tagged Arithmetic** — build what's behind `defmulti`
10. **Generic Arithmetic** — mix integers, rationals and reals

## When you're done

You should be able to:

- Choose between multimethods and protocols for a given problem.
- Define hierarchies with `derive` and dispatch on them.
- Implement protocols with `defrecord`, `extend-protocol`, and `reify`.
- Say what each of the two makes easy to add: a type, an operation, or a
  combination.
- Build data-directed systems where new types don't require editing
  existing code.

## Where to go deeper

- SICP 2.4–2.5 (tagged data, data-directed programming, coercion)
- Clojure Reference: [Multimethods and Hierarchies](https://clojure.org/reference/multimethods)
- Clojure Reference: [Protocols](https://clojure.org/reference/protocols)
- Clojure Reference: [Datatypes (defrecord, deftype)](https://clojure.org/reference/datatypes)

## Run all tests for this aspect

```bash
clojure -M:test -r 'clojure-course\.polymorphism-and-protocols\..*'
```

Or run a single exercise:

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-01-multimethod-shape-area-test
```
