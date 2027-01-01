# Course Map

**Students do the modules in this order: Clojure, Haskell, Prolog, Erlang.** The documentation
relies on that. The tools don't.

This file says what students can do when they reach a module, and where the modules meet. Read it
before you write or change any text that students see.

## Rules

1. **Use what they know.** Text, hints and comments may use everything that an earlier module
   taught, without explaining it again. Never write "you don't need to know Haskell for this".
2. **Show it, don't only name it.** Each module has its own container, which contains only that
   module. So a link to another module's file is dead there. Say where it was ("exercise 06/06 of
   the Haskell module"), and show the few lines that matter.
3. **A reference has to earn its place.** Use one when
   - the same problem comes back, and the point is what changed,
   - an old habit misleads here (`=` in Prolog is neither of the two that they know), or
   - it replaces an explanation.

   Most exercises need none.
4. **A reference must not give the answer away.** If the comparison *is* the answer, it belongs in
   the solution's comment, or in `after.md`.
5. **Something they've already built isn't a puzzle again.** A problem may return only if the new
   language changes what the problem is. Then say what they did last time, and go further.
6. **Check every "in the languages you know".** From Haskell on, those include the earlier modules.
   "You've never seen this" is often wrong by then.
7. **No looking ahead.** An exercise never needs a later module. A README may say in one sentence
   where an idea comes back.
8. **The tools stand alone.** Each module has its own container, test script and tests. Nothing that
   runs may need a file or a program from another module.

## What students can do when they arrive

### Before Haskell, from Clojure

| They can | From |
|----------|------|
| Read a program as expressions with values, and write recursive functions | 01 |
| Use `map`, `filter`, `reduce`, `comp` and `partial`, and write the first three themselves | 02 |
| Turn recursion into a loop with an accumulator, and say when that isn't possible | 03 |
| Work with data that never changes: maps, vectors, sets, trees. Hide a representation behind functions | 04 |
| Choose behavior by type or by value: multimethods and protocols. Say what each makes easy to add | 05 |
| Tell a value from an identity. Use atoms, refs with transactions, and agents. Avoid races and deadlocks | 06 |
| Treat code as data, write macros, and know when not to | 07 |
| Write an interpreter: environments, closures, `let` as a shorthand for a function call | 08 |
| Match patterns with variables, join facts, and apply rules until nothing new appears | capstone |

**New in Haskell:** types, laziness by default, effects as values, laws. Not new: purity as a habit,
recursion, higher-order functions, immutable data.

### Before Prolog, also from Haskell

| They can | From |
|----------|------|
| Define functions by cases, with patterns. Read a type as a claim | 01 |
| Choose data so that wrong values can't be written. Return errors as values | 02 |
| Use endless data and take what they need. Keep "what's possible" apart from "how far we look" | 03 |
| Let the type choose the behavior. Run one evaluator on numbers, ranges and formulas | 04 |
| State laws, and find and shrink counterexamples with random tests | 05 |
| Read `do`, treat a list as "any of these", and write a parser from small ones | 06 |
| Write a program against abilities, and run it in several ways | 07 |
| Put facts into types. Use transactions that wait | 08 |
| Explore every path of a program, and solve for inputs that break it | capstone |

**New in Prolog:** relations without a direction, holes in data, search that's built in, constraints,
tables. From Clojure's capstone they've written facts, rules, one-way matching and a fixed point, but
as the *author* of the engine, and without holes in the facts.

### Before Erlang, also from Prolog

| They can | From |
|----------|------|
| Ask one definition several questions, and say which questions end | 01, 03 |
| Use unification, and terms with holes | 02 |
| Steer a search, and use negation and the cut | 04 |
| Write grammars that read and print | 05 |
| State constraints first and search last | 06 |
| Write an interpreter for a language in itself, and change it | 07 |
| Use tables, and check every state of a small system | 08 |
| Find attacks on a protocol by leaving open what nobody has decided | capstone |

**New in Erlang:** processes that share nothing, failure as something to plan for, more than one
machine. Its syntax comes from Prolog: atoms, capital letters for variables, `[H | T]`, a dot at the
end, clauses. What looks the same isn't always: `=` matches in one direction only, clauses are tried
in order and never again, and `,` is "and then".

## Where the modules meet

The same problem, or the same idea, in more than one module. Each later one must go somewhere new.

| Topic | Clojure | Haskell | Prolog | Erlang |
|-------|---------|---------|--------|--------|
| `map`, `filter`, `reduce` from scratch | 02/04–06 | 01/05–06 | | |
| Joining functions | 02/07, 02/09 | 01/04 | 07/01 | |
| Newton's method | 01/05 | 03/05 | | |
| Accumulators | 03/01–05 | 03/07 | 03/05, 05/06 | |
| Remembering results | 06/07 | 03/06 | 08/01, 08/04 | |
| Ranges of numbers | 04/09 | 03/10, 04/09 | 06/02 | |
| Trees: walk, map, fold | 03/07, 04/08, 05/08 | 02/07, 04/05–06, 06/05 | | |
| A new case, or a new operation | 05/07, 05/08 | 02/03, 04 | | |
| Behavior chosen by type | 05 | 04 | | |
| A value that may be missing | 04/01, 06/07 | 01/09 | 02/04 | 01/05 |
| States that exclude each other | 07/09 | 02/04, 08/03 | | 01/03, 01/08 |
| Transactions | 06/02, 06/06, 06/10 | 08/06–07 | | 01/06 |
| Races | 06/04, 06/05 | | 03/10, 08/07 | |
| Interpreters | 05/07, 08 | 02/08–09, 04/09–10, 07/07–10 | 07/02–05 | |
| Parsing | 08/01, 08/10 | 06/08–10 | 05 | 01/07, 01/10 |
| Code as data | 07 | | 07 | |
| Keep a macro or an effect out of the logic | 07/08, 07/10 | 07/05–06 | | |
| Facts, rules, and "until nothing new appears" | capstone | | 01, 04/10, 08/01, 08/03 | |
| Patterns with variables | capstone | | 02 | 01/01–02 |
| Run-length encoding | | 01/08 | 06/04 | |
| The Multiple Dwelling puzzle | | 06/06 | 04/03 | |
| Choosing the search order | | 03/09, 06/07 | 04/08 | |
| Types and programs | | 01/07 | 02/08, 07/09 | |
| Random tests, or every small case | | 05 | 08/09 | |
| Print and parse agree | | 04/08, 06/10 | 05/05 | 01/10 |
| State as the sum of what happened | 02/10, 03/10 | 05/08 | | 01/09 |
