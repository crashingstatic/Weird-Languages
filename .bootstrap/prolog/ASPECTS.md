# Prolog Aspects

**Status: designed and prototyped. No exercises are written yet.**

This is the brief for the Prolog module: what it teaches, why Prolog, and the 80
exercises in order. The capstone has its own brief in `CAPSTONE.md`. The code in
`prototype/` shows that the capstone and the boldest exercises work.

---

## What this module is for

### What makes Prolog worth learning

Every language you've used runs functions: arguments go in, a result comes out. Even
Haskell, which looks so different, works that way.

Prolog has no functions. You state what is true, and then you ask questions. The same few
lines answer "is this right?", "what would make it right?" and "what are all the ways?",
because nothing in them says which part is the input.

### The paradigm

**Haskell declares what values *are*. Prolog declares what relations *hold*.** Both are
called declarative, and the difference between them explains both languages. Take joining
two lists:

| | What you write | What you can ask |
|---|---|---|
| Haskell | `xs ++ ys` *is* this list | What is it? |
| Prolog | `joined(Xs, Ys, Zs)` *holds* for these three lists | What is `Zs`? What is `Ys`, given the other two? What are all the ways to split `Zs`? |

Three ideas carry this, and each depends on the others:

| Idea | What it means | What it makes possible |
|------|---------------|------------------------|
| **Relations** | A program is a set of facts and rules. There are no inputs, outputs or return values. | One definition checks, computes, runs backward and lists every answer. |
| **Unification** | `=` makes two terms equal by filling in their holes. Data can have parts that aren't known yet. | You can use an answer before you've found it. This is what lets a relation run in any direction. |
| **Search** | When a choice fails, Prolog goes back and tries the next one. | Your code holds only the rules of the problem. The loop, the stack and the undo are built in. |

The price is that search has an order. A true statement in the wrong place can run forever,
and the module spends as much time on that as on the elegant part.

### What is much easier here

Every aspect has at least one exercise marked **[payoff]**. Its `PROBLEM.md` first shows
what the problem costs in a language the student knows, then asks for the Prolog version.

| Problem | Why it is hard elsewhere | What makes it easy here | Exercise |
|---------|--------------------------|-------------------------|----------|
| Infer types, or write a program that has a given type | A unification engine, then a separate search | Three typing rules, run in either direction | 02/08, 07/09 |
| Parse *and* print a format, or assemble *and* disassemble | Two programs that drift apart | One grammar | 05/05, 05/08 |
| Turn a checker into a generator (serial keys, check digits, sizes that wrap) | Work out the inverse by hand, or loop over everything | Ask the checker what it would accept | 06/03, 06/07, 06/08 |
| Solve puzzles and schedules | Write the search and the pruning | State the constraints and ask | 06/05, 06/09 |
| Explain an answer, or find the rule that's wrong | Instrument the code | A Prolog interpreter is three clauses, so change that instead | 07/05, 07/08 |
| Analyze things that go in circles (networks, call graphs, pointers) | Worklists and visited sets | One `:- table` line | 08/01, 08/06 |
| Check every order in which threads can run | A model checker | "Every order" is a relation | 03/10, 08/07 |
| Reason about an attacker who can send anything | You can't list every message | Leave a hole, and fill it only when something needs it | capstone |

### What is unique to Prolog, and what isn't

- **Not unique:** pattern matching, recursion on lists and immutable data. Clojure and
  Haskell have them too. Constraint solvers and Datalog engines exist as libraries for
  many languages.
- **Unique among the languages this audience is likely to know:** matching that fills
  holes on *both* sides, definitions that run in several directions, search as part of the
  language, and unfinished data as an ordinary value. The libraries give you one of these at a
  time. In Prolog they are the language.

### What Prolog is worse at

Say this plainly in the module. There are no types, so a misspelled name quietly means
"no" (01/09). A correct rule in the wrong order may never end (01/07). `\+` means "I
couldn't prove it", not "it's false" (04/05). Ordinary arithmetic only runs one way
(03/05). Cuts can make a definition wrong for questions its author didn't think of (04/07).
And it's a poor choice for programs that are mostly number crunching or input and output.

---

## How it fits with the other modules

Any module can be done first, so nothing here assumes the others.

- **SICP.** Section 4.4 builds a small Prolog, and 4.3 builds its search. The other two
  modules only touch these. This module also covers constraint propagation (3.3.5).
- **Clojure.** Its capstone *builds* a Datalog engine: facts and rules, without holes in the
  data. This module starts where that stops.
- **Haskell.** Six exercises marked **[contrast]** solve a problem that the Haskell module
  also solves. `PROBLEM.md` shows the Haskell answer in a few lines, explained for people
  who haven't done that module, and ends with one question to think about.

| Problem | Haskell says what the value is | Prolog says what holds | Here | There |
|---------|-------------------------------|------------------------|------|-------|
| Types and programs | You write the six functions, and the compiler checks their types | You write the typing rules, and Prolog finds the six functions | 07/09 | 01/07 |
| Mistakes in names | The compiler stops you | Nothing does, so you write the check | 01/09 | 02 |
| A logic puzzle | A list of all combinations, filtered | The rules, and nothing else | 04/03 | 06/06 |
| Parse and print | Two functions, and a law that says they agree | One grammar, so there's nothing to disagree | 05/05 | 04/08, 06/10 |
| Run-length encoding | `encode`, `decode`, and a law | One relation | 06/04 | 01/08 |
| Trusting a tool | Random programs, checked by laws | *Every* small case, smallest first | 08/09 | 05 |

- **Capstones.** Clojure's finds patterns in facts about code (the idea behind CodeQL), and
  Haskell's finds inputs that crash a program (the idea behind KLEE and angr). This one
  finds flaws in a *design*: security protocols that are broken even when every line of code is
  right.

---

## How the exercises build on each other

As in Haskell, one thread runs through the module: messages between Alice and Bob, and
Eve, who controls the network between them.

```
02 Messages with holes ─┬─► 04 What Eve can read ───┬─► 08 Small attacker ─┐
                        └─► 05 Protocol notation ───┤                      │
03 Every order ───────────► 08 Skip equal orders ───┤                      ▼
04 Shortest first ──────────────────────────────────┼─────────────────► CAPSTONE
06 Time windows ────────────────────────────────────┤
07 Proof trees, goals that wait ────────────────────┘
```

| Core piece | Built in | Used by |
|------------|----------|---------|
| Messages with holes, fresh copies | 02/09–10 | 04, 05, 08, capstone |
| `every_order` | 03/10 | 08 |
| `shortest` | 04/08 | 04/09, 05/07, 08, capstone |
| `readable`, `can_make`: what Eve can read and build | 04/10 | 08, capstone |
| Message and protocol notation | 05/09–10 | 08, capstone |
| Time windows | 06/10 | capstone |
| Proof trees | 07/05 | 07/06, 07/08, capstone |
| Goals that wait | 07/10 | capstone |
| Fewer orders, exhaustive checks, the small attacker | 08/08–10 | capstone |

The three rules from the Haskell module apply here too: core pieces come last in each
aspect, later exercises import the student's own code, and `--use-solutions` swaps in
reference versions of every earlier exercise.

---

## The aspects

---

## Aspect 01 — Facts, Rules and Queries

**SICP:** 4.4.1
**Big idea:** A program is a list of things that are true. A query with holes asks how to
fill them, so one rule answers many questions.
**Why it matters:** This is the whole language in miniature, limits included.
**Prerequisites:** None.
**Vocabulary:** fact, rule, query, predicate, `name/2`, atom, variable, `_`, `,`, `;`,
`dif/2`.

1. **[T1] first-facts** — Fill in facts about who may log in where. Then ask with the hole in
   a different place each time.
2. **[T1] first-rule** — Fill in a rule whose two conditions share a variable.
3. **[T1] either-way** — Add a second rule for the same predicate. Both are tried.
4. **[T2] who-can-read [payoff]** — Users, groups and files. One rule answers "can Ann read
   it?", "who can?" and "what can Ann read?".
5. **[T2] shared-passwords** — Find accounts with the same password hash. Without `dif`,
   every account matches itself.
6. **[T2] reachable** — One hop, two hops, then any number, on a network with no cycles.
7. **[T2] order-matters** — Correct rules that never finish. Reorder them until every
   question ends. A cycle in the network still defeats them, until 08/01.
8. **[T3] org-chart** — Design facts and rules for managers, teams and shared bosses, given
   only the questions.
9. **[T3] nobody-checks-names [contrast]** — Misspell a user, and the answer is a calm
   `false`. Write `problem/1`, which lists facts that mention things that don't exist.
10. **[T3] attack-paths [payoff]** — Hosts, open services, known holes and stored
    credentials. Which machines can an attacker take over, and starting from where?

---

## Aspect 02 — Terms with Holes

**SICP:** 4.4.2, 4.4.4
**Big idea:** `=` isn't assignment or a test. It makes both sides the same, by filling in
holes on either side.
**Why it matters:** Unification is the engine under everything that follows. It's also what
type checkers use.
**Prerequisites:** Aspect 01.
**Vocabulary:** term, compound term, functor, hole (unbound variable), unify, `=`, `is`,
`==`, `@<`, `copy_term/2`, occurs check.

1. **[T1] fill-the-holes** — Fill in terms so that each pair unifies.
2. **[T1] equals-is-not-assignment** — `X = 1 + 2` and `X is 1 + 2` give different answers.
   Fill in which one each line needs.
3. **[T1] take-apart-and-build** — One clause that both reads a line's end points and draws
   vertical lines.
4. **[T2] self-filling-dictionary [payoff]** — Look up a key in a tree with holes. If the
   key is missing, the lookup *adds* it.
5. **[T2] counting-with-terms** — Numbers as `s(s(z))`. One definition adds, subtracts and
   lists every way to split a number.
6. **[T2] derivative** — Symbolic derivatives (SICP 2.3.2), with one clause per rule.
7. **[T2] same-or-could-be** — "Is identical", "could become equal" and "must differ" are
   three questions. Fix a rule that asks the wrong one and quietly fills a hole.
8. **[T3] infer-types [payoff]** — Types for variables, functions and calls: three rules.
   `x(x)` shows why the occurs check matters.
9. **[T3] messages-with-holes [core]** — Describe what Alice and Bob send and expect. What
   they can't know yet is a hole, so they accept more than their designer meant.
10. **[T3] fresh-copies [core]** — Two runs of one script, each with its own holes and its
    own secrets. *Uses 09.*

---

## Aspect 03 — Relations on Lists

**SICP:** 2.2, 3.3.2
**Big idea:** Recursion on lists is familiar. What's new is that the finished definition
runs in directions you didn't plan.
**Why it matters:** Most Prolog programs are list relations, and knowing which directions
end is the main skill.
**Prerequisites:** Aspects 01–02.
**Vocabulary:** `[H|T]`, base case, direction, termination, accumulator, difference list.

1. **[T1] in-the-list** — Fill in the recursive clause. Then ask which lists contain `x`.
2. **[T1] joined** — Fill in `joined/3`. Join, split, and find the missing half.
3. **[T1] built-from-joined** — Prefix, suffix, last and neighbors, each with one or two
   uses of 02.
4. **[T2] split-or-join** — One relation that splits text at a separator and joins it
   again. *Uses 02.*
5. **[T2] one-way-arithmetic** — Length and sum with `is`. They work forward and raise an error
   or loop backward. Aspect 06 fixes this.
6. **[T2] reverse-twice** — The obvious version, then a fast one with an accumulator. Then
   find out which directions still end.
7. **[T2] lists-with-a-hole** — A queue that adds at the end in constant time, because the
   end is a hole (SICP 3.3.2).
8. **[T3] groups** — `[a,a,b]` and `[[a,a],[b]]`, related in both directions.
9. **[T3] sorted-by-definition** — A sorted list is a permutation that's in order. Write that,
   watch it work on 5 items and stall on 12, and then write insertion sort.
10. **[T3] every-order [core] [payoff]** — Every way to interleave several threads' steps.
    Find the orders that lose money from a bank account, and check whether a log is possible.

---

## Aspect 04 — Backtracking and Cut

**SICP:** 4.3
**Big idea:** Search is built in, so your job is to steer it: test early, stop when you're done,
and know what a cut throws away.
**Why it matters:** This is where Prolog programs get fast, and where they go wrong.
**Prerequisites:** Aspects 01–03.
**Vocabulary:** choice point, backtracking, generate and test, `between/3`, `findall/3`,
`\+`, `!`, `->`, `once/1`, green and red cuts.

1. **[T1] try-the-next** — Fill in a search for Pythagorean triples.
2. **[T1] collect-answers** — Fill in `findall` to gather, count and take the best answer.
3. **[T1] multiple-dwelling [contrast]** — SICP 4.3.2's logic puzzle. Fill in the rules.
4. **[T2] test-early** — A map-coloring program that generates everything and then tests.
   Move each test up until it fits within a tenth of the steps.
5. **[T2] not-proven** — `\+` with an unfilled hole gives wrong answers. Fix three rules by
   reordering or by using `dif`.
6. **[T2] cut-the-rest** — Overlapping cases that leave choices behind. Add cuts that change
   the work done, but not the answers.
7. **[T2] cut-that-lies [payoff]** — A firewall where the first matching rule wins. With a cut it
   judges packets correctly, but asked "what gets in?" it misses some. Write it so both work.
8. **[T3] shortest-first [core] [payoff]** — A search that tries short answers before long
   ones. Solve the water jugs with it.
9. **[T3] shortest-program [payoff]** — Find the shortest instruction sequence that swaps
   two registers without a third. *Uses 08.*
10. **[T3] what-eve-can-read [core]** — Given what Eve has heard, work out everything she can
    open and everything she can build. A key heard late opens a message heard early.
    *Uses 02/09.*

---

## Aspect 05 — Grammars That Run Both Ways

**SICP:** 4.3.2 (parsing natural language)
**Big idea:** A grammar is a relation between text and structure. So it parses, prints and
generates.
**Why it matters:** Many security bugs come from two programs that read the same text
differently.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** DCG, `-->`, `phrase/2`, `{ }`, terminals, character codes, left recursion.

1. **[T1] first-grammar** — Fill in a grammar for greetings, and list every sentence.
2. **[T1] under-the-arrow** — Fill in the plain rule that `-->` stands for. It's 03/07's list
   with a hole.
3. **[T1] names-and-numbers** — Fill in conditions inside `{ }`.
4. **[T2] nested-lists** — Parse `(a (b c) d)` into a term, for any depth.
5. **[T2] print-with-the-same-rules [payoff] [contrast]** — One grammar that parses *and*
   prints query strings. The obvious version prints forever. Find out why.
6. **[T2] minus-goes-left** — `8-3-2` is 3, not 7. The natural rule never ends. Write one
   that does.
7. **[T2] two-readings [payoff]** — One parser uses the first `role=`, and another uses the
   last. Find the shortest request on which they disagree. *Uses 04/08.*
8. **[T3] assembler-and-back [payoff]** — A few x86 instructions, assembled and disassembled
   by one grammar. Then start at the wrong byte, and find the instructions hidden inside others.
9. **[T3] message-notation [core]** — Read and print `{Na, A}pk(B)`. *Uses 02/09.*
10. **[T3] protocol-files [core]** — Whole files: steps, claims and comments, with the line
    number of the first mistake. *Uses 09.*

---

## Aspect 06 — State the Constraints

**SICP:** 3.3.5
**Big idea:** `X #= Y + 2` is a fact about two numbers, even when you know neither. State all
the facts first, and search last.
**Why it matters:** Arithmetic finally runs both ways. This is also the closest thing here
to an SMT solver.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** CLP(FD), `#=`, `ins`, domain, propagation, `all_different`, `label`,
`labeling`.

1. **[T1] arithmetic-both-ways** — Replace `is` in 03/05's length and sum. Now they run
   backward.
2. **[T1] narrow-then-try** — Fill in `SEND + MORE = MONEY`. See how much Prolog knows before
   it tries a single digit.
3. **[T1] check-digit [payoff]** — Fill in the check for card numbers. The same code finds
   the check digit, or a digit that can't be read.
4. **[T2] run-length [contrast]** — `encode` and `decode` as one relation. *Uses 03/08.*
5. **[T2] sudoku [payoff]** — The rules of the game are the program.
6. **[T2] choose-well** — N queens. State constraints instead of testing, then pick which
   variable to try first. Compare the work with 04/04's approach.
7. **[T2] serial-keys [payoff]** — You're given the function that checks a serial number.
   Turn it into one that makes them.
8. **[T3] size-that-wraps [payoff]** — `malloc(n * size)` in 32 bits. Find an `n` that gets a
   small buffer, or show that a guard rules it out.
9. **[T3] schedule [payoff]** — Tasks with lengths, dependencies and a limited number of
   machines. Find the earliest finish.
10. **[T3] time-windows [core]** — Events in order, timestamps and a maximum age. Find the
    earliest schedule, or show that there's none.

---

## Aspect 07 — Programs as Data

**SICP:** 4.1, 4.4.4
**Big idea:** Rules are terms, so a program can read them. Prolog's interpreter in Prolog
is three clauses, and changing one gives you a new language.
**Why it matters:** Debuggers, explanations and sandboxes stop being products you wait
for.
**Prerequisites:** Aspects 01–05.
**Vocabulary:** goal, `call/N`, `clause/2`, `=..`, meta-interpreter, proof tree.

1. **[T1] goals-are-terms** — Fill in `call` with goals built from parts, and with goals
   that are missing arguments.
2. **[T1] three-clauses** — Fill in the interpreter.
3. **[T1] any-term** — Fill in a relation that finds every name in any term.
4. **[T2] limit-the-depth [payoff]** — Add a depth limit. 01/07's rules now find their
   answers in *any* order, without being edited. *Uses 02.*
5. **[T2] why [core] [payoff]** — Return a proof tree with each answer, and explain an
   attack path from 01/10. *Uses 04.*
6. **[T2] unused-rules** — Which rules did a set of queries never need? *Uses 05.*
7. **[T2] sandbox [payoff]** — Run a stranger's query with an allowlist. Reject hidden calls,
   such as `call` with a goal that's built while running.
8. **[T3] find-the-wrong-rule [payoff]** — A sort gives a wrong answer. Walk its proof tree,
   ask which steps are right, and name the faulty rule. *Uses 05.*
9. **[T3] programs-from-types [payoff] [contrast]** — Write rules that produce programs from
   types. They write all six functions from Haskell's 01/07, and find none for `a -> b`.
   *Uses 02/08, 04.*
10. **[T3] wait-until-known [core]** — An interpreter that puts off goals about unfilled
    holes, and returns to them once something fills the hole.

---

## Aspect 08 — Searches That Finish

**SICP:** 4.4.3
**Big idea:** "No answer" only means something if the search was complete. Tables make
endless searches end, and small exhaustive checks show whether to believe them.
**Why it matters:** A tool that reports "no attack found" must be able to say what it
looked at.
**Prerequisites:** All earlier aspects.
**Vocabulary:** tabling, `:- table`, fixpoint, left recursion, state space, symmetry, sound,
complete.

1. **[T1] one-line-fix [payoff]** — Add one line to 01/07. It now ends on networks with
   cycles, with the rules in any order.
2. **[T1] remember-answers** — Table a slow Fibonacci. Count the steps before and after.
3. **[T1] natural-grammar** — 05/06's rule, written the obvious way and tabled.
4. **[T2] cheapest-route [payoff]** — A table that keeps only the smallest cost.
5. **[T2] dead-code** — Functions that nothing calls, directly or not. `\+` is safe here,
   because the table is finished first.
6. **[T2] points-to [payoff]** — Which objects can each pointer refer to? Four assignment
   rules that need each other's answers.
7. **[T2] both-inside [payoff]** — Can two threads hold the lock at once? Find the order that
   breaks a naive lock, and show that Peterson's algorithm has none.
8. **[T3] skip-equal-orders [core]** — Most interleavings differ only in ways that don't
   matter. Skip those, and show that no result is lost. *Uses 03/10.*
9. **[T3] every-small-case [core] [contrast]** — Compare a fast checker with a slow, obvious
   one on every small input, smallest first. Find the planted bug. *Uses 04/08.*
10. **[T3] small-attacker [core]** — Try every message Eve can build, up to a size limit,
    against a toy login protocol. It's slow and simple, and the capstone is checked against
    it. *Uses 04/10, 08, 09.*

---

## Rules for writing the exercises

These replace the Clojure-specific parts of `COURSE_AUTHORING_SPEC.md`. Everything else
in the spec applies. Items marked ✔ were tried and work.

**Toolchain.** SWI-Prolog 11.0.4, the stable release at the time of writing. Everything the
module needs ships with it. ✔ Version 10 also works. ✔ Ubuntu 24.04 installs 9.0.4, which
does **not**: its test library rejects the time limit option. ✔ The runner must check the
version and say so. For the student container, start from the official `swipl:11.0.4` image,
which exists for Intel and ARM.

**Layout.** As in Haskell: one module per exercise in `src/`, one test file in `test/`, and
exercise folders with `PROBLEM.md`, `.solutions/` and links.

**Names.** Never ask for a predicate that the library already has. If a student hasn't written
`append/3`, Prolog quietly uses its own and the test passes. ✔ Ask for `joined/3` instead.

**Start tests with `-g`, never from an `:- initialization(...)` line in a file.** Such a goal
runs while the file is still loading, and time limits never fire there. ✔ This happened in both
10.0.2 and 11.0.4, even for `repeat, fail`.

**Limits.** Give every `begin_tests` a `timeout`. ✔ Also run with `--stack-limit=128m`, so
that runaway recursion fails in under a second instead of filling a gigabyte. ✔ To test how
much *work* a solution does, count inferences. They don't depend on the machine. ✔

**Blanks.** Use `___`. To Prolog that's an ordinary variable, which matches anything, so an
unsolved starter could pass. The test kit must turn any clause that contains one into an error
that names the line. ✔ It works for facts, rules and grammars.

**Ask in every direction.** Test each direction that `PROBLEM.md` promises. For each, compare
*all* the answers, which also shows that the search ends. Sort them unless the order is the
lesson. For endless answers, take the first few with `limit/2`. ✔

**Leftover choices.** A test that succeeds with choices left prints a warning but passes. ✔
Add `nondet` to such tests, except where leaving none is the lesson (04/06).

**No lambdas (`>>`).** With `library(yall)` loaded, a lambda that used a variable from outside
didn't see its value, and gave a wrong answer without an error. ✔ Naming the variable
(`{C}/[X]>>...`) fixes it, but a small helper predicate is clearer.

**The occurs check.** `set_prolog_flag(occurs_check, true)` in one file changes every file
loaded with it. ✔ Exercises use `unify_with_occurs_check/2`. Only the capstone sets the flag.

**Libraries.** Import the predicates you need by name. Importing everything gives students
warnings about names they happen to choose. ✔

**Text.** Grammars need character codes, so write `` `text` `` in tests. `phrase` rejects
`"text"`. ✔

**Mistakes that I made, so students will too.** Each is worth a hint, and they make good
planted mistakes:

- A grammar that asks for a part before it knows the whole's shape parses well, and prints
  forever. ✔ (05/05)
- A cut used to stop a counter also cancelled the choices made before it. Use `between/3`. ✔
- With times from 0 to 1000, one search didn't finish in 30 seconds. With 0 to 60 it took
  one second. Keep domains small. ✔ (06/10)
- A test helper that calls a goal keeps what the goal filled in, so the next check starts
  from the wrong place. Wrap it in `\+ \+`. ✔

**Prove that tests catch bugs.** As for Haskell: write the mistakes that each exercise warns
about, and check that the solution passes and that the starter and every mistake fail. Give
the module its own `gates.py` with the same commands as Haskell's. A mistake must load without
errors. In searches, also test
that the *shortest* answer has the right length. Two of the capstone's planted bugs still found
an attack, just a longer one. ✔

---

## Left out on purpose

`assert` and `retract` as program state, Definite Clause Grammars with pushback, Constraint
Handling Rules, attributed variables, web and database libraries, threads, and other
logic languages (miniKanren, Mercury, Answer Set Programming). The module README should
list them under "Where to go next".

---

## End of aspects

After aspect 08, the student moves on to the capstone in `CAPSTONE.md`.
