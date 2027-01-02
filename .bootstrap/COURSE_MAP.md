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
   the Clojure module", or "Clojure's 06/06" where the short form reads better), and show the few
   lines that matter.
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
| Choose behavior by type or by value: multimethods and protocols. Say what each makes easy to add, and extend types they didn't write | 05 |
| Tell a value from an identity. Use atoms, refs with transactions, and agents. Avoid races and deadlocks. Wait for something without polling (`promise`), and put work off (`delay`) | 06 |
| Treat code as data, write macros, keep them thin, and know when not to write one | 07 |
| Write an interpreter: environments, closures, `let` as a shorthand for a function call. The parser was given | 08 |
| Write a rule engine: match patterns with variables, join facts, and apply rules until nothing new appears | capstone |

**New in Haskell:** types, laziness by default, effects as values, laws, patterns that can fail to fit,
functions of one argument. Not new: purity as a habit, recursion, higher-order functions, immutable
data. They know that `map` is lazy, and have met one endless sequence, `(range)` in 03/06.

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
| Put facts into types. Use transactions that wait, and share work among threads | 08 |
| Explore every path of a program, and solve for inputs that break it | capstone |

**New in Prolog:** relations without a direction, holes in data, search that's built in, constraints,
tables. In Clojure's capstone they wrote the *engine*: matching with variables on one side, and a loop
that stops when nothing new appears. The rules were in its tests and its README, so writing rules is
new, but `grandparent`, `ancestor` and `reachable` aren't. Their engine always finished, gave each
answer once, and could only repeat values from the facts. Prolog does none of that.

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
| **Functions and lists** | | | | |
| `map`, `filter`, `reduce` from scratch | 02/04–06 | 01/05–06 | 07/01 | |
| Something to start from: `(+)` is 0 | 02/06 | 04/02 | | |
| Joining functions | 02/07, 02/09 | 01/04 | | |
| Joining two lists | | 01 | 03/02 | |
| Accumulators, and when you need none | 03/01–05 | 01/03, 01/06, 03/07 | 03/05, 05/06, 07/09 | |
| Fibonacci | 01/09 | 03/02 | | |
| Newton's method | 01/05 | 03/05 | | |
| A function that remembers data | 01/02, 04/04, 08/07, 08/09 | | | 02/01–02 |
| Several answers in one pass | 02/10 | 04/07 | | |
| Runs of equal items | 03/05 | 01/08, 05/01 | 03/08, 06/04 | |
| A queue | 06/08 | | 03/07 | 02/08 |
| Sorting, stated as a law | | 05/04 | 04/04 | |
| **Data and types** | | | | |
| Trees: walk, map, fold | 03/07–09, 04/08 | 02/07, 04/05–06, 06/05 | | |
| Shapes, and a shape made of shapes | 05/01, 05/04 | 02/02 | | |
| A new case, or a new operation | 05/07, 05/08 | 02/03, 04 | | |
| Behavior chosen by type | 05 | 04 | | |
| A tag on a value, at run time or in the type | 05/09 | 08/01, 08/05 | | |
| A value that may be missing | 04/01–02, 04/07, 05/02, 08/03 | 01/09, 06/02 | 02/04 | 01/05 |
| Only one way to build a value | 04/04, 04/05 | 02/06, 08/08 | | |
| States that exclude each other | 07/09 | 02/01, 02/04, 08/03 | | 01/03, 01/08 |
| State as the sum of what happened | 02/10, 03/10 | 02/09, 05/08 | | 01/09, 08/07 |
| Types and programs | | 01/07 | 02/08, 07/09 | |
| Using a value before it exists | | 03/08 | 02/04, 03/06 | |
| Ranges of numbers | 04/09 | 03/10, 04/09, capstone 4 | 06/01–02, 06/06 | |
| **Time and threads** | | | | |
| Transactions | 06/02, 06/06 | 08/06–07 | | 01/06 |
| What's undone after a failure | 06/06 | 07/03, 07/09 | | 04/04 |
| Races | 06/04, 06/05, 06/08 | 08/09 | 03/10, 08/07 | 02/04–05, 08/03 |
| Locks and their order | 06/10 | | | 03/09, 04/05 |
| Waiting without polling | 06/08 | 08/06–07, 08/09 | | 02/08, 03 |
| When is the work over? | 06/09 | 08/09 | | 02/10 |
| Work that's put off | 06/07, 07/04 | 03 | 07/10, capstone 4 | |
| Remembering results | 06/07 | 03/06, 03/08 | 08/01, 08/04 | |
| **Languages** | | | | |
| Code as data | 07 | | 07 | |
| Your own `if` | 07/02, 07/04, 08/05 | 03/03 | | |
| A notation that's only a shorthand | 08/08 | 06/03 | 05/02 | |
| Which variable does this name mean? | 07/06, 07/08, 08/09, capstone 6 | | 02/10, 07/02 | |
| An environment for variables | 08/03–04 | 01/10, 02/09, 07/07 | 02/08, 07/02 | |
| Keep a macro or an effect out of the logic | 07/04, 07/08, 07/10 | 07/05–06 | | |
| Interpreters | 05/07, 08 | 02/08–09, 04/09–10, 07/07–10 | 07/02–07, 07/10 | |
| Parsing | 08/01, 08/10 | 06/08–10 | 05, 08/02 | 01/07, 01/10 |
| Precedence, and grouping from the left | 07/05 | 04/08, 06/09 | 05/06, 08/02 | |
| Print and parse agree | 05/07 | 04/08, 06/10 | 05/05 | 01/10 |
| Which code ran, and which mattered | | 07/09 | 07/06 | |
| Code that you don't trust | | 07/06 | 07/07 | 04/10 |
| **Search and proof** | | | | |
| Facts, rules, and "until nothing new appears" | capstone | | 01, 04/10, 08/01, 08/03, 08/06 | |
| Patterns with variables | capstone | | 02 | 01/01–02 |
| "For each of these, if" | 04/06 | 06/06 | | |
| The Multiple Dwelling puzzle | | 06/06 | 04/03 | |
| Pythagorean triples | | 06/07 | 04/01 | |
| Choosing the search order, and how deep to look | 03/08 | 03/09, 06/07, 08/10, capstone 3, 6, 8 | 01/07, 04/01, 04/08, 06/06, 07/04 | |
| Solving for the inputs of a check | | 03/10, capstone 4–6 | 06/07, 06/08 | |
| A third answer: unsure, undefined, still waiting | | 03/10, capstone 4 | 07/10, 08/05 | |
| "Not" needs a search that's finished | | | 04/05, 08/03, 08/05 | |
| Random tests, or every small case | | 05, 06/10, 07/08, capstone 7 | 08/07, 08/09, capstone 8 | 08/09 |
| Making programs | | 05/09 | 04/09, 07/09 | |
| Finding bugs by reading a program, or by running it | capstone | capstone | | |
