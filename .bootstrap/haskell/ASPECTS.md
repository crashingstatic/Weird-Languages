# Haskell Aspects

**Status: all 8 aspects and the capstone are written. Where this file and an exercise
disagree, the exercise is right.**

This is the brief for the Haskell module: what it teaches, why Haskell, and the 80
exercises in order. The capstone has its own brief in `CAPSTONE.md`.

---

## What this module is for

### What makes Haskell worth learning

In C, a function's type tells you what goes in and what comes out. In Clojure there wasn't
one. Neither tells you that the function also writes a file, reads the clock or changes a
global. You find out by reading the body, and the body of everything it calls.

In Haskell, the type tells you. A function `Int -> Int` can't touch the outside world,
and one that can says so in its type. That one rule changes how you design, test and
debug, and several other techniques only work because of it. (The type still doesn't
promise that a function finishes, or never throws.)

### The paradigm

**A program is a set of equations between values, and the compiler checks the claims you
make about them.** Three ideas carry it, and each depends on the others:

| Idea | What it means | What it makes possible |
|------|---------------|------------------------|
| **Purity** | Calling a function with the same arguments always gives the same result, and does nothing else. | You can swap a call for its result, run things in any order or in parallel, and test without mocks. |
| **Laziness** | Nothing is computed until something needs it. This is only workable because of purity: if order could be observed, you couldn't leave it to the runtime. | You can describe an infinite set of possibilities in one place and decide how much to explore in another. |
| **Types as claims** | Types describe what's possible, including which effects can happen. | Mistakes become compile errors, and the compiler picks behavior from the type you ask for. |

Clojure's version of functional programming is *data first*: open maps, a few general
functions, and trust in the programmer. Haskell's is *types first*. The two modules are
meant to disagree, and the student should finish with an opinion.

### What is much easier here

Every aspect has at least one exercise marked **[payoff]**, and these are the main ones.
Its `PROBLEM.md` first shows what the problem costs in a language the student knows, then
asks for the Haskell version.

| Problem | Why it is hard elsewhere | What makes it easy here | Exercise |
|---------|--------------------------|-------------------------|----------|
| Explore an endless space of possibilities, and choose the search order separately | The search order ends up mixed into the code that generates the options | Laziness: build the whole infinite tree, then search it | 03/09, 06/07, capstone |
| Fill in values that depend on each other (dynamic programming, spreadsheets) | You must work out a safe order first | Laziness: cells refer to the finished table | 03/06, 03/08 |
| Run the same program normally, with ranges, and with unknowns | One interpreter per meaning, which drift apart | Type classes: one evaluator, and the value type decides | 04/09 |
| Solve a puzzle by trying every combination | Nested loops, flags and early exits | A list means "any of these", so the code is just the rules | 06/06 |
| Decode binary data into nested types | Decoders are wired together by hand | The compiler builds the decoder from the type you ask for | 04/04 |
| Find the input that breaks a stateful component | Examples only cover what you thought of | Purity makes random tests repeatable, and types generate the inputs | 05/08 |
| Write a parser for a real grammar | A generator tool, or hand-written state handling | Parsers are values you combine | 06/10 |
| Limit what a plugin or handler may do | Sandboxes and code review | Its type lists the effects it may use | 07/06 |
| Wait for whichever of several shared resources is ready | Condition variables, and locks that don't combine | Transactions that wait, joined with `orElse` | 08/07 |

### What is unique to Haskell, and what isn't

The audience may know Rust or Swift, so lessons must not oversell.

- **Not unique:** sum types with exhaustive matching, no nulls, generics with
  constraints, choosing an implementation by return type (Rust's traits do this), and
  property testing (it started in Haskell and has since been copied widely). They are
  taught because the rest of the module needs them.
- **Unique among the languages this audience is likely to know:** effects that are
  visible in every type and enforced, laziness as the default, code that is generic over
  the *kind of effect* it runs in, and transactions that can wait and be combined.

### What Haskell is worse at

Say this plainly in the module. Memory use is hard to predict, because unevaluated work
piles up (03/07 makes the student fix one). Algorithms built on in-place updates take
more ceremony (08/04). Error messages can be long, and a debugger is less useful when
evaluation order isn't the source order.

---

## How it fits with the Clojure module

Students have done the Clojure module, its capstone included. `../COURSE_MAP.md` says what
they can do by then, and where the modules meet. The exercises refer to what the student
wrote there, and don't explain it again. Where both modules cover a topic, this one goes
somewhere different.

- **SICP.** The Clojure module covers most of chapters 1 to 4.1. It skips streams (3.5),
  lazy evaluation (4.2) and nondeterministic programs (4.3). Those three are where
  Haskell is strongest, so they become the center of this module.
- **Shared topics.** Both modules cover Newton's method, interval arithmetic and
  transactions. Each returns here with a different point: separating the loop from its
  stopping rule, running a program on ranges, and waiting inside a transaction.
- **What isn't a puzzle anymore.** Recursion over lists, `map` and `filter`, search trees,
  and data that never changes. Where such a function is needed, it's a quick port next to a
  new one: `zipWith` in 01/05, `delete` in 02/07.
- **What looks the same and isn't.** `reduce` and `foldr`, parentheses, `=`, a call with too
  few arguments. The module's README has a table.
- **Capstones.** Clojure builds a Datalog engine, the idea behind CodeQL. Haskell builds
  a symbolic executor, the idea behind KLEE and angr. Together they cover two major ways
  to find bugs by analyzing code.

---

## How the exercises build on each other

In the Clojure module, most exercises stand alone. Here, **one small language runs
through the whole module.** Each aspect ends by adding a piece to it, later aspects
import that piece, and the capstone combines them all.

```
01 Store ───────► 02 Language ───────► 04 Number-like values ─► 07 Machines ─────┐
                       │                     ▲                      ▲            │
                       │               03 Interval                  │            ▼
                       ├─► 05 Random programs ─► 06 Parser          │        CAPSTONE
                       │                                            │            ▲
                  03 Tree of choices ───────► 06 Tree as a monad ───┘            │
                       └──────────────────► 08 Confirmed findings, worker pool ──┘
```

| Core module | Built in | Used by |
|-------------|----------|---------|
| `Store` | 01/10 | 02, 04, 07, capstone |
| `Expr`, `Cond`, `Stmt`, `run`, `opposite`, `simplify` | 02/08–10 | 04 to 07, capstone |
| `Tree`, `bfs`, `dfs`, `cutoff`, `unfoldTree` | 03/09 | 04, 06, 07, 08, capstone |
| `Interval`, `bisect` | 03/10 | 04, capstone's solver |
| `Render` | 04/08 | 06, capstone's reports |
| `Domain`: run on numbers, ranges or expressions | 04/09–10 | 05, 07, capstone |
| Random program generator, trusted properties | 05/09–10 | 06, 07, capstone |
| `Monad Tree`, `parseProgram` | 06/07–10 | 07, capstone |
| `Machine`, `exec`, the ordinary machine | 07/07–08 | capstone |
| `Finding`, worker pool, parallel search | 08/08–10 | capstone |

Three rules keep this from becoming a trap:

1. **Core pieces come last in each aspect.** Exercises 01–07 teach the idea on small,
   separate problems. A student who struggles there hasn't broken anything.
2. **Later exercises import the student's own code.** Seeing your aspect 01 store hold
   symbolic values in the capstone, unchanged, is the point.
3. **Nobody gets stuck because of an old bug.** The test runner has a `--use-solutions`
   option that swaps in reference versions of every *earlier* exercise.

---

## The aspects

Tiers follow `COURSE_AUTHORING_SPEC.md`: **T1** (01–03) fill in the blank, **T2**
(04–07) guided, **T3** (08–10) open. **[core]** marks a piece used later. *Uses* lists
what an exercise builds on.

For T3 core exercises, the starter provides the data types, because later aspects depend
on them. The student still designs the functions.

---

## Aspect 01 — Programs as Equations

**SICP:** 1.1–1.3
**Big idea:** A definition is an equation. You can replace a call with its body, on
paper, and always get the right answer. You write the type first, and it narrows down
what the code can be.
**Why it matters:** In Clojure, change was rare and easy to see, but an atom still had a
history. Here you can read one line without knowing what ran before it. And types do work
that Clojure left to the reader.
**Prerequisites:** The Clojure module. Recursion, `map`, `filter`, `comp` and data that never
changes aren't puzzles anymore. Equations with patterns, one argument at a time, types and
`foldr` are.
**Vocabulary:** type signatures, pattern matching, guards, `where`, currying, partial
application, `(.)`, `zipWith`, `foldr`, type variables, `Maybe`, typed holes.

1. **[T1] first-equations** — `area`, and `perimeter` as a single call of `area`. Run it
   before changing anything: GHC reports the type each blank must have, and lists
   candidates. Working from that message is a skill the whole module relies on.
2. **[T1] guards-and-patterns** — Both conditions of `clamp`, and a `fizzBuzz` whose answers
   are right and whose patterns are all `_`. GHC warns about each equation that can't be
   reached.
3. **[T1] walk-a-list** — `countWhere` is given. `climbs` counts the items that are larger
   than the one before them. Its pattern takes two items, and dropping the second one is the
   trap.
4. **[T2] partial-application** — Write `between`, `applyTwice`, and a small pipeline
   built with `(.)`. Every function takes one argument, so `applyTwice applyTwice applyTwice`
   makes sense (SICP 1.41).
5. **[T2] my-map-filter** — `map` and `filter` as a quick port, and `zipWith` as the puzzle.
6. **[T2] my-foldr** — Write `foldr`, then `map`, `filter` and `takeWhile` with it. Why isn't
   it `reduce`? *Uses 05.*
7. **[T2] one-possible-answer [payoff]** — Implement six functions given only their
   types, such as `(a -> b -> c) -> b -> a -> c`. Each type allows just one sensible
   definition. Lesson: a general type is a strong promise about behavior.
8. **[T3] run-length** — `encode` and `decode`, where `decode (encode xs) == xs`.
   *Uses 06. Tested as a law in 05/01.*
9. **[T3] maybe-instead-of-null** — `safeHead`, `safeDiv`, `firstMatch`, and one function
   that needs all three. The nested `case` staircase is deliberate: 06/02 removes it.
10. **[T3] store [core]** — Named values: `readVar`, `writeVar`. The value type is left
    open (`Store v`), so the same code later holds numbers, ranges and unknowns.

---

## Aspect 02 — Data That Can't Be Wrong

**SICP:** 2.1, 2.3
**Big idea:** Describe exactly the values that make sense, and no others. Then the
compiler checks that every function handles all of them.
**Why it matters:** A struct with three booleans has eight states, and so does a Clojure map
with three optional keys. Perhaps four of them make sense. The other four are bugs waiting
for a caller. Here you can't build them.
**Prerequisites:** Aspect 01.
**Vocabulary:** `data`, constructors, records, exhaustive matching, `Either`, `newtype`,
export lists, recursive types, `deriving`.

1. **[T1] traffic-light** — Fill in the last case of `next`, and write `previous` with it,
   without listing any cases. That only works because there are exactly three lights.
2. **[T1] shapes** — The simple shapes are given. Fill in `area` and `scale` for a `Group`,
   a shape made of shapes.
3. **[T1] new-constructor** — A constructor has been added to a type used by four
   functions. Follow the compiler's warnings to every place that needs a new case.
4. **[T2] connection-states [payoff]** — `PROBLEM.md` shows a C struct with flags and
   nullable fields. Redesign it so that "closed, with a live session" can't be written.
5. **[T2] errors-with-reasons** — Validate a config, returning `Either` a reason or a
   result. *Uses 01/09.*
6. **[T2] valid-ports-only** — A `newtype` whose constructor isn't exported, so every
   `Port` in the program is valid. A test proves that forging one doesn't compile.
7. **[T2] search-tree** — The tree from Clojure's 04/08, now for any ordered type. New, and
   the puzzle: `delete`.
8. **[T3] expressions [core]** — The language's arithmetic and conditions: `evalExpr`,
   and `opposite`, which negates a condition. *Uses 01/10.*
9. **[T3] statements [core]** — Assignment, `if`, `while` and `assert`: write `run`,
   which returns the final store or the fault. *Uses 08.*
10. **[T3] simplify [core]** — Shrink an expression without changing its meaning.
    `0 - y` is a tempting mistake that 05/10 will catch. *Uses 08.*

---

## Aspect 03 — Compute Only What's Needed

**SICP:** 3.5, 4.2
**Big idea:** Writing down a value and computing it are separate events. So you can
define something infinite, and let whoever uses it decide how much of it exists.
**Why it matters:** This is the biggest break from every language the student knows. In
Clojure, some sequences were lazy. Here, everything is. That separates *what the
possibilities are* from *how far we look*, which most loops mix.
**Prerequisites:** Aspects 01, 02.
**Vocabulary:** thunk, `undefined`, `iterate`, `takeWhile`, lazy arrays and maps,
strictness, `foldl'`, bang patterns.

1. **[T1] endless-lists** — Fill in definitions of the naturals and the powers of two. First
   the student sees that their own `myMap` from 01/05 works on an endless list.
2. **[T1] fibs-from-fibs** — Complete two lists defined in terms of themselves.
3. **[T1] what-gets-computed** — `myIf` is given: in Clojure, it had to be a macro. Fill in
   `allTrue`, a `foldr` that can stop. Tests pass `undefined` wherever a value shouldn't be
   needed.
4. **[T2] hamming** — All numbers with no prime factor above 5, in order (SICP 3.56).
5. **[T2] generate-then-stop** — Newton's method, which was a loop in Clojure's 01/05, as an
   endless list of guesses, and a separate `within` that decides when to stop. Reuse
   `within` for a second problem without changing it (SICP 3.5.3).
6. **[T2] edit-distance [payoff]** — Dynamic programming with no fill order: the array's
   cells refer to the array.
7. **[T2] when-laziness-hurts** — An average that builds up a million unevaluated
   additions. The same loop with `recur` was fine in Clojure. Find out why, and fix it with
   strictness. The honest exercise.
8. **[T3] spreadsheet [payoff]** — Evaluate cells whose formulas read other cells, in any
   order. The core of the solution is one line.
9. **[T3] tree-of-choices [core] [payoff]** — `Tree`, with `dfs`, `bfs`, `cutoff` and
   `unfoldTree`. On an endless tree, `bfs` finds an answer that `dfs` never reaches.
10. **[T3] bisect [core]** — Given a test that answers yes, no or can't tell for a whole
    range, find a number that passes by splitting ranges. *Uses 09. Becomes the
    capstone's solver.*

---

## Aspect 04 — Behavior Chosen by Type

**SICP:** 2.4–2.5
**Big idea:** A type class connects a type to its behavior, and the compiler works out
which behavior you need, even from the type of the *result*.
**Why it matters:** An object carries its methods, so there must be an object first. A
Clojure protocol looks at its first argument, which is the same limit. A type class doesn't
need one. That lets one piece of code mean different things depending on the type you ask it
for.
**Prerequisites:** Aspects 01–03.
**Vocabulary:** `class`, `instance`, constraints, `Semigroup`, `Monoid`, `foldMap`,
`Functor`, instances that need other instances.

1. **[T1] first-instance** — An `Ord` instance whose results are given. Fill in the
   conditions, and get sorting for free.
2. **[T1] combine-two** — Fill in `<>` for a type that tracks a minimum and maximum.
3. **[T1] instances-from-instances** — Fill in instances for pairs and lists. The pair's
   conditions are missing, and GHC's error leads to them.
4. **[T2] decode-what-you-ask-for [payoff]** — Decode bytes into whatever type the caller
   names, such as `(Bool, [Word16])`. The compiler assembles the decoder.
5. **[T2] fold-the-tree** — Write `foldMap` for the tree from 03/09, and get length, sum,
   search and maximum without writing them. In Clojure's 03/07 to 03/09, each of those was a
   function of its own.
6. **[T2] map-the-tree** — Write `Functor` for `Tree`. Then work out why it would be a
   mistake for 02/07's search tree. *Uses 02/07, 03/09.*
7. **[T2] many-answers-one-pass** — Combine several monoids to get count, sum and range
   in one walk. *Uses 02, 05.*
8. **[T3] render [core]** — Turn programs back into source text, with only the
   parentheses that are needed. *Uses 02/08–09.*
9. **[T3] numbers-or-ranges [core] [payoff]** — One evaluator, `evalIn`, that works for
   any `Domain`. Write instances for `Int` and `Interval`, and the same expression gives
   an answer or a range of possible answers. *Uses 02/08, 03/10.*
10. **[T3] unknowns [core]** — Make `Expr` itself a `Domain`. Running a program now gives
    a formula in terms of its inputs. This is symbolic execution, and it's one instance.
    *Uses 09, 02/10.*

---

## Aspect 05 — Laws, Not Examples

**SICP:** none
**Big idea:** State what must be true for *every* input and let the computer look for a
counterexample. Then have it shrink the counterexample to the smallest one.
**Why it matters:** For a security researcher this is familiar: it's fuzzing with a
specification. Purity makes it practical. A failing input always fails again, and nothing
needs resetting between runs.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** property, `Gen`, `Arbitrary`, shrinking, `==>`, `classify`, model-based
testing. Also `<$>`, `<*>` and `pure`, for generators only. Aspect 06 explains them in general.

**How these are tested.** A property takes the function under test as an argument. The
test runs it on a correct version, which must pass, and on several broken ones, which
must all fail.

1. **[T1] first-law** — Fill in the round-trip law for run-length encoding. *Uses 01/08.*
2. **[T1] read-the-counterexample** — A law that is false. Use the shrunk counterexample
   to find the missing condition.
3. **[T1] combining-laws** — Fill in associativity and identity for 04/02's type. Then write
   an operation that obeys both and is still the wrong one.
4. **[T2] catch-the-bad-sort** — Write a law that accepts a correct sort and rejects eight
   broken ones. "The output is ordered" isn't enough.
5. **[T2] check-any-monoid** — One reusable law checker for every `Monoid`. Use it to find
   three numbers that show that `Sum Double` breaks a law. *Uses 03.*
6. **[T2] generate-valid-data** — A generator that only makes valid search trees, and a
   check that they aren't all tiny. *Uses 02/07.*
7. **[T2] shrink-well** — Write `shrink` so that a known bug is reported with its
   smallest possible input.
8. **[T3] break-the-cache [payoff]** — A cache with a planted bug that needs several
   operations in the right order. Test it against a simple model and find the sequence.
9. **[T3] random-programs [core]** — Generate programs in the language that never use an
   unassigned variable. Loops need care: a random condition almost never loops twice and
   then stops, so build some that do. *Uses 02/08–09.*
10. **[T3] trust-your-tools [core]** — Laws for `simplify`, `opposite` and interval
    arithmetic, strong enough to catch planted bugs in each. *Uses 02/08, 02/10, 04/09.*

---

## Aspect 06 — Effects Are Values

**SICP:** 3.1 (as a contrast), 4.3
**Big idea:** An action is an ordinary value that describes something to do. Failing,
keeping state, trying alternatives, parsing and doing I/O all combine through the same
small interface.
**Why it matters:** Most languages build each of these in: exceptions, mutable variables,
generators, `async`. In Clojure, a macro could add one. Here they're ordinary functions, and
you'll write four of them.
**Prerequisites:** Aspects 01–05.
**Vocabulary:** `IO`, `do`, `>>=`, `pure`, `Functor`, `Applicative`, `Monad`,
`traverse`, `guard`, `Alternative`.

Do not open with a definition of "monad", and don't use an analogy. Students write
`andThen` for several types, notice it is the same function each time, and only then
learn its name.

1. **[T1] actions-in-a-list** — Fill in a function that picks which actions to run from a
   list. Building the list prints nothing.
2. **[T1] and-then** — Fill in `andThen` for `Maybe`, and flatten the staircase from
   01/09.
3. **[T1] do-notation** — Rewrite 02/08's `evalExpr` with `do`. The nesting disappears. It's a
   shorthand, like `let` in Clojure's 08/08.
4. **[T2] state-from-scratch** — Build `State` and use it to number a tree's leaves.
   *Uses 03/09.*
5. **[T2] one-traverse** — Use `traverse` to validate, look up, number and print a list.
   It's the same function each time, and only the effect changes. *Uses 04.*
6. **[T2] multiple-dwelling [payoff]** — SICP 4.3.2's logic puzzle. Lists already provide
   "try every possibility", so the solution is the puzzle's rules, written down.
7. **[T2] search-any-order [core] [payoff]** — Write `Monad` for `Tree`. Search all
   Pythagorean triples with no upper limit: the list version never finishes, and the tree
   version with `bfs` does. *Uses 03/09, 06.*
8. **[T3] parser-core [core]** — A `Parser` type, its instances, `many` and `<|>`.
9. **[T3] parse-expressions [core]** — Precedence and left associativity. In Clojure's 07/05,
   the student solved both on a finished list. Here the text comes one character at a time.
   *Uses 08.*
10. **[T3] parse-programs [core] [payoff]** — The whole language. The main test is a law:
    parsing any rendered random program gives it back. *Uses 09, 04/08, 05/09.*

---

## Aspect 07 — One Program, Many Meanings

**SICP:** 4.1–4.3
**Big idea:** Write a program against a list of *capabilities* instead of a fixed effect.
Whoever runs it decides what those capabilities do.
**Why it matters:** It is dependency injection, checked by the compiler. A function's
type lists everything it may do, so a test can supply pure replacements, and code you
don't trust can't do anything that isn't on the list.
**Prerequisites:** Aspects 01–06.
**Vocabulary:** `StateT`, `ExceptT`, `lift`, effect order, classes over monads, `forall`,
associated types.

1. **[T1] stack-two-effects** — Fill in a stack calculator that keeps state *and* can
   fail.
2. **[T1] lift** — Fill in the `lift` that runs an inner effect from the outer one.
3. **[T1] order-matters** — Fill in the two ways to combine state and failure. One keeps
   the changes made before the failure and the other undoes them.
4. **[T2] statet-from-scratch** — Build `StateT`. *Uses 06/04.*
5. **[T2] test-without-mocks** — Business logic that logs and reads a clock, run once
   with real I/O and once purely in a test.
6. **[T2] least-privilege [payoff]** — Give a plugin exactly two capabilities. Tests show
   that a plugin using them compiles, and one that tries to open a file does not.
7. **[T2] machine [core]** — The starter provides the `Machine` class: read, write,
   branch, crash. Write `exec`, which runs the language on *any* machine.
   *Uses 02/09, 04/09.*
8. **[T3] ordinary-machine [core]** — The machine that runs programs normally. It must
   agree with `run` from 02/09 on random programs. *Uses 07, 05/09.*
9. **[T3] coverage-machine** — Same `exec`, but it records which branches ran. Measure
   how much of a program random inputs reach, and find a branch they miss.
10. **[T3] every-path-machine** — A machine whose branches go *both* ways, giving a tree
    of every path. A loop makes the tree endless, and `bfs` handles it. The capstone
    starts from here. *Uses 07, 03/09, 06/07.*

---

## Aspect 08 — Types as Guarantees

**SICP:** none
**Big idea:** Types can record facts that don't exist at run time: this string was
escaped, this door is open, this bug was reproduced. Forget the step that makes the fact
true, and the program doesn't compile.
**Why it matters:** Aspect 02 ruled out bad *values*. This rules out bad *sequences of
steps*, which is where many vulnerabilities live.
**Prerequisites:** Aspects 01–07.
**Vocabulary:** phantom types, `DataKinds`, `GADTs`, `runST`, `STM`, `TVar`, `retry`,
`orElse`, `coerce` and type roles, `forkIO`, `evaluate`.

1. **[T1] units** — Fill in types so that adding meters to feet doesn't compile.
2. **[T1] tainted-input** — Fill in the types that force user input through an escaping
   function before it can reach a query.
3. **[T1] door-states** — Fill in signatures so only an open door can be closed.
4. **[T2] sealed-mutation** — A sieve that updates an array in place, inside a pure
   function. The type system proves that the mutation can't leak out.
5. **[T2] typed-terms** — Merge 02/08's expressions and conditions into one type whose
   evaluator needs no error cases, because ill-typed terms can't be built.
6. **[T2] wait-for-funds** — A transfer that *waits* for enough money, with no condition
   variables. `payAll` pays several people at once, or nobody yet. Doing I/O inside a
   transaction doesn't compile. *Builds on Clojure's 06/06 and 06/08.*
7. **[T2] whichever-comes-first [payoff]** — Combine two waiting transactions into one
   that takes whichever is ready, without editing either. *Uses 06.*
8. **[T3] confirmed-findings [core]** — A `Finding` is a candidate until it's reproduced.
   Only `confirm` can make a confirmed one, and only confirmed ones can be reported. Hiding
   the constructor isn't enough, because `coerce` can still forge one. *Uses 07/08.*
9. **[T3] worker-pool [core]** — Workers share a queue and add to it as they go. Stopping
   at the right moment is the hard part with locks, and one `retry` here. *Uses 06.*
10. **[T3] parallel-search [core]** — Search 03/09's tree with the pool. Results must be
    the same for one worker or eight. *Uses 09.*

---

## Rules for writing the exercises

These replace the Clojure-specific parts of `COURSE_AUTHORING_SPEC.md`. Everything else
in the spec applies. Items marked ✔ were tried and work.

**Toolchain.** GHC 9.10.3 and cabal 3.16.1.0, both recommended by `ghcup` at the time of
writing. ✔ Test libraries: `hspec` and `QuickCheck`. Everything else ships with GHC. The
base language is `GHC2021`; only aspects 07 and 08 turn on extensions.

**Layout.** Same as Clojure, for the same reason: a module's name must match its path.
Starters live in `src/`, tests in `test/`, and each exercise directory has `PROBLEM.md`,
`.solutions/` and links to its starter and test.

**Running one exercise.** `./check 03/09` wraps `runghc`. It loads only that exercise and
what it imports, so a type error elsewhere doesn't get in the way. ✔ Keep the script
working on bash 3.2, which is what macOS ships.

**Test files.** Start from an existing one. Import `TestKit`, which supplies hspec, the
timeout and shorter failure reports. Its `shouldBe` cuts off long output, so a wrong
answer that is an endless list still gives a report. ✔ For T3, add the
`-fdefer-out-of-scope-variables` line that 01/08's test has. Then functions the student
hasn't written yet fail one test at a time, instead of stopping the whole file. ✔

**Blanks.** Use `_`, not `___`. With `-fdefer-typed-holes`, a starter with blanks still
compiles, GHC prints each blank's type, and the test fails when it reaches one. ✔

**Tests that something must not compile.** Run GHC on a short snippet from inside the
test, with `compiles` and `isRejected` from `CompileKit`. Always pair two snippets: legal use compiles, and misuse is rejected *with the
expected error code*. Otherwise a typo in the snippet looks like success. ✔ Get the code
from a real run. My first guess was wrong.

**Timeouts.** Every test needs one. A 10-second limit stops both tight loops and runaway
recursion. ✔ Also set `GHCRTS=-K64m`: without it, one runaway recursion used 2.5 GB
before it failed, and with it the same test fails in under a second. ✔ Don't use a heap
limit (`-M`), because reaching it ends the whole run. ✔ `TestKit` stops a test that has made
4 GB of data. A student who collects an endless list in an accumulator, as in Clojure, would
otherwise fill the memory in 10 seconds. ✔

**Starters whose types are the puzzle.** A blank in a type signature is an error, so give
a type that's too loose (`add :: Length a -> Length b -> Length c`) and ask for a better one.
If no starter can compile, list the exercise in `starters_that_dont_compile` in the mistakes
file. Don't use `-fdefer-type-errors`: it hides the errors that the student needs to see. ✔

**Look at what an unsolved starter shows.** A blank next to `show` or a class method often
gives "Ambiguous type variable" instead of the blank's type. Then the starter doesn't compile
at all. Give that line, or add a type. In T3 tests, call polymorphic helpers such as `holds`
through a local function with a type, so that GHC says "Variable not in scope: f :: ..." and
shows the type it wants. ✔

**Tests of laws.** `LawKit` has `holds`, `catchesABug` and `samples`. A law only catches a bug
if it gives False. One that crashes or reaches a blank fails the test. Without that rule, one
unsolved starter passed 14 of 18 tests. ✔

**Tests of threads.** `Threads` has helpers. Prove that two things happen at the same time by
making them wait for each other (`meet`), not by measuring time. A deadlock then ends the test
at once, because GHC notices it. ✔

**GHCi examples in `PROBLEM.md`.** Run every one, and read all of its output. `import` only
works for modules that are already loaded. For others, use `:add`, and then import the
exercise's own module again. ✔

**Don't catch `SomeException` inside a timed test.** The timeout is itself an exception,
so a catch-all handler swallows it and the test carries on. ✔ Catch the specific type.

**Prove that tests catch bugs.** Passing the solution and failing the starter isn't
enough. For each exercise, also write the mistakes it warns about in
`mistakes/<aspect>.toml`, then run `python3 .bootstrap/haskell/gates.py <aspect>`. It
checks the solution, the starter and every mistake. A mistake must compile and then fail,
because a typo would also "fail". The first version of the capstone's checks missed two of
seven planted bugs. One needed a law for `opposite` plus exhaustive testing over small inputs, and
the other needed the counting loops now described in 05/09.

**Instances in other modules.** Some instances are written in a later aspect than their
type, such as `Monad Tree`. GHC warns about these "orphans". Turn the warning off, and
explain it once in aspect 04.

---

## Left out on purpose

Category theory, lenses, free monads, Template Haskell, type-level arithmetic, and web
or database libraries. The module README should list them under "Where to go next".

---

## End of aspects

After aspect 08, the student moves on to the capstone in `CAPSTONE.md`.
