# Prolog Aspects

**Status: built, in `languages/prolog/`: all 80 exercises, the capstone and the student container.**

This is the brief for the Prolog module: what it teaches, why Prolog, and the 80
exercises in order. If this file and an exercise disagree, the exercise is right. The capstone
has its own brief in `CAPSTONE.md`.

---

## What this module is for

### What makes Prolog worth learning

Clojure and Haskell run functions: arguments go in, a result comes out. They look very different
from each other, and both work that way.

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
| Parse, print *and* autocomplete a format | Three programs that drift apart | One grammar | 05/04, 05/05, 05/08 |
| Use a value before it exists (forward jumps, a street you only have clues about) | Two passes, or fix-up lists | Leave a hole. It fills in everywhere at once. | 02/04, 03/06, 03/09 |
| Turn a checker into a generator (serial keys, check digits) | Work out the inverse by hand, or loop over everything | Ask the checker what it would accept | 06/03, 06/07 |
| Find the rule behind some examples, and the next question to ask | Guess, test, repeat | Put the holes in the *rule* | 06/08 |
| Solve puzzles and schedules | Write the search and the pruning | State the constraints and ask | 06/05, 06/09 |
| Explain an answer, or find the rule that's wrong | Instrument the code | A Prolog interpreter is three clauses, so change that instead | 07/05, 07/08 |
| Analyze things that go in circles (maps, games, pointers) | Worklists and visited sets | One `:- table` line | 08/01, 08/05, 08/06 |
| Check every order in which threads can run | A model checker | "Every order" is a relation | 03/10, 08/07 |
| Reason about an attacker who can send anything | You can't list every message | Leave a hole, and fill it only when something needs it | capstone |

### What is unique to Prolog, and what isn't

- **Not unique:** pattern matching, recursion on lists and immutable data. Clojure and
  Haskell have them too. Constraint solvers and Datalog engines exist as libraries for
  many languages, and students have written a small one of each by now.
- **Unique among the languages that students know by then:** matching that fills
  holes on *both* sides, definitions that run in several directions, search as part of the
  language, and unfinished data as an ordinary value. The libraries give you one of these at a
  time. In Prolog they are the language.

### What Prolog is worse at

Say this plainly in the module. There are no types, so a misspelled name quietly means
"no" (01/09). A correct rule in the wrong order may never end (01/07). `\+` means "I
couldn't prove it", not "it's false" (04/05). Ordinary arithmetic only runs one way
(03/05). Cuts can make a definition wrong for questions its author didn't think of (04/07).
And it's a poor choice for programs that are mostly number crunching or input and output.

### Making the old way fail

The point of this module is to make engineers think in a way they haven't before. Prolog
alone doesn't do that. Someone with the habit of functions will write a function with an extra
output argument, watch it work, and miss everything above.

So the tests must refuse it. **For every T2 and T3 exercise, a good solution in the style the
student already knows must fail.** The test asks a question that this style can't answer: the
same relation with the hole somewhere else, a value used before it's known, or an answer
within a limited amount of work. The tables below name the habit and the question for each one.

Security appears because it's full of such questions, but it's only a setting. About fifteen
of the 80 exercises use it, and none needs any background.

---

## How it fits with the other modules

Students have done the Clojure and the Haskell module, capstones included. `../COURSE_MAP.md` says
what they can do by then, and where the modules meet. The exercises refer to what the student wrote
there, and don't explain it again.

- **SICP.** Section 4.4 builds a small Prolog, and 4.3 builds its search. The other two
  modules only touch these. This module also covers constraint propagation (3.3.5).
- **Clojure.** Its capstone *builds* a Datalog engine. Students wrote the matching and the loop that
  stops when nothing new appears. So `ancestor` and `reachable` aren't new, and writing rules is.
  That engine always finished, gave each answer once, and could only repeat values from the facts.
  Aspect 01 shows that Prolog does none of these: a fact can have a hole (01), an answer can be
  built (06), and a true rule can run forever (07).
- **Haskell.** Its tree of choices, with `dfs`, `bfs` and `cutoff`, is what aspect 04 compares
  Prolog's search with. Six exercises marked **[contrast]** come back to a topic of that module.
  `PROBLEM.md` shows what the student did there in a few lines, goes further, and has one question
  to think about.
- **What looks the same and isn't.** `=`, two rules for one name (every one that fits counts, and
  not only the first), capital letters, and `f(x)` inside another term, which isn't a call.

| Problem | Haskell says what the value is | Prolog says what holds | Here | There |
|---------|-------------------------------|------------------------|------|-------|
| Types and programs | You write the six functions, and the compiler checks their types | You write the typing rules, and Prolog finds the six functions | 07/09 | 01/07 |
| Mistakes in names | The compiler stops you | Nothing does, so you write the check | 01/09 | 02 |
| A logic puzzle | A list of all combinations, filtered | The rules, with numbers, so that you can ask which one is broken | 04/03 | 06/06 |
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

After each aspect's exercises, a table lists the **first instinct** for every T2 and T3
exercise: what an experienced C or Java developer would write, or what the student wrote in the
earlier modules. The last column is the question in the test that this instinct can't answer.
Every one of them is written down in the exercise's `old-way.pl`, and `gates.py` checks that the
test rejects it. T1 exercises only teach notation, so they have no row.

---

## Aspect 01 — Facts, Rules and Queries

**SICP:** 4.4.1
**Big idea:** A program is a list of things that are true. A query with holes asks how to
fill them, so one rule answers many questions.
**Why it matters:** This is the whole language in miniature, limits included. Students know the idea
from the engine they wrote, and see where Prolog goes further.
**Prerequisites:** The Clojure and Haskell modules.
**Vocabulary:** fact, rule, query, predicate, `name/2`, atom, variable, `_`, `,`, `dif/2`,
`\+`.

1. **[T1] first-facts** — Work out from a few clues who teaches what, and ask with the hole in a
   different place each time. Kurt can teach *every* course. That's one fact, with a hole in it.
2. **[T1] first-rule** — Fill in rules whose conditions share a variable. The third rule has three
   conditions, and somebody fits if one of them is left out.
3. **[T1] either-way** — Add a second rule for the same predicate. Both are tried, unlike
   Haskell's equations. The rule that only turns the question around worked in the Clojure engine.
   Here it never ends.
4. **[T2] who-can-read [payoff]** — Users, groups and files. One rule answers "can Ann read
   it?", "who can?" and "what can Ann read?".
5. **[T2] shared-birthdays** — Find pairs of people born on the same day. Without `dif`,
   everyone matches themselves.
6. **[T2] reachable** — `ancestor` from the Clojure capstone, on a map with no round trips. It
   only said *that* you can get there. `route/3` also builds the way, as `stop(madrid, direct)`,
   and `one_stop` is a question about a route.
7. **[T2] order-matters** — Correct rules that never finish. Reorder them until every
   question ends. A round trip still defeats them, until 08/01.
8. **[T3] org-chart** — Design facts and rules for managers, teams and shared bosses, given
   only the questions. `same_level` climbs on both sides at once.
9. **[T3] nobody-checks-names [contrast]** — Misspell a name, and the answer is a calm
   `false`. Write `problem/1`, which lists facts that mention things that don't exist. This
   exercise introduces `\+` for known values. 04/05 shows what goes wrong with holes.
10. **[T3] attack-paths [payoff]** — Machines, the programs they run, known holes and stored
    passwords. Which machines can an intruder take over, and starting from where? They keep every
    password they find, so a step isn't a relation between two machines, and this isn't `reachable`
    again.

| | First instinct | What it can't answer |
|---|---|---|
| 04 | A function for each question | Tests ask one predicate, with the hole in three places |
| 05 | Rule out "the same person" first, with `\=` | "Which pairs?", since two holes could still be equal ✔ |
| 06 | A loop with a fixed number of hops | A longer trip, from either end |
| 07 | The order of conditions is only style | Anything: it never ends |
| 08 | Write each answer down as a fact | The same questions after the test hires someone |
| 09 | Wait for an error about the typo | Which facts are wrong? |
| 10 | Start with one machine, and add others until nothing new comes out, as in the Clojure capstone | "Where would an intruder have to start?" |

---

## Aspect 02 — Terms with Holes

**SICP:** 4.4.2, 4.4.4
**Big idea:** `=` isn't assignment or a test. It makes both sides the same, by filling in
holes on either side.
**Why it matters:** Unification is the engine under everything that follows. It's also what
type checkers use.
**Prerequisites:** Aspect 01.
**Vocabulary:** term, compound term, functor, hole (unbound variable), unify, `=`, `is`,
`==`, `copy_term/2`, occurs check.

1. **[T1] fill-the-holes** — Work out what a hole becomes when two terms are made the same. In one
   of the six, two holes become one before anything is known.
2. **[T1] equals-is-not-assignment** — `X = 1 + 2` and `X is 1 + 2` give different answers.
   Fill in which one each rule needs. Do two formulas have the same value? Neither `=` nor one `is`
   can tell.
3. **[T1] take-apart-and-build** — `ends`, `vertical` and `reversed`: facts that read lines and
   also draw them.
4. **[T2] self-filling-dictionary [payoff]** — Look up a name that isn't there yet, and get a
   hole. When someone adds the value later, *your* copy of the answer fills in.
5. **[T2] counting-with-terms** — Numbers as `s(s(z))`. One definition adds, subtracts and
   lists every way to split a number. Also `doubled` and `less`.
6. **[T2] circuits-backward [payoff]** — Describe AND, OR and XOR as tables of facts, and wire
   up an adder. Then give it the sum and ask for an input. You have built subtraction.
7. **[T2] same-or-could-be** — "Is identical", "could become equal" and "must differ" are
   three questions, asked about lost luggage. The obvious answer quietly fills a hole.
8. **[T3] infer-types [payoff]** — Types for variables, functions and calls: three rules.
   `x(x)` shows why the occurs check matters.
9. **[T3] messages-with-holes [core]** — Describe what Alice and Bob send and expect. What
   they can't know yet is a hole, so they accept more than their designer meant.
10. **[T3] fresh-copies [core]** — Two runs of one script, each with its own holes and its
    own secrets. Then two runs that still share one hole. *Uses 09.*

| | First instinct | What it can't answer |
|---|---|---|
| 04 | A missing key gives `null`, or `Nothing` | What was the value you handed me before it was known? ✔ |
| 05 | Add with a loop, and write subtraction separately | All pairs that add up to 3 |
| 06 | Compute each gate's output | Which input gives this output? ✔ |
| 07 | `=` is a harmless comparison | Is the hole still a hole afterward? ✔ |
| 08 | Compute a type from the argument types | A function whose argument type nobody states |
| 09 | Check the fields you expect, and trust the rest | What else would Bob accept? |
| 10 | Reuse the template | Two runs with different values ✔ |

---

## Aspect 03 — Relations on Lists

**SICP:** 2.2, 3.3.2
**Big idea:** Recursion on lists is familiar. What's new is that a finished definition runs in
directions you didn't plan, and that a list can be used before it's complete.
**Why it matters:** Most Prolog programs are list relations, and knowing which directions
end is the main skill.
**Prerequisites:** Aspects 01–02.
**Vocabulary:** `[H|T]`, direction, termination, difference list.

1. **[T1] in-the-list** — Fill in the recursive clause. Then ask which lists contain `x`.
2. **[T1] joined** — Haskell's `++` next to a relation that has no value. Where does the result
   go? Then join, split, and find the missing half.
3. **[T1] built-from-joined** — Prefix, suffix, last and neighbors, each with one or two
   uses of 02.
4. **[T2] split-or-join** — One relation that splits text at a separator and joins it
   again. *Uses 02.*
5. **[T2] one-way-arithmetic** — Length and sum with `is`. They work forward. Backward, they
   raise an error or never end. Find out which questions are safe. `longer` needs no number, so it
   can keep all its directions. Aspect 06 fixes the others.
6. **[T2] labels-before-they-exist [payoff]** — Translate a program whose jumps point to lines
   you haven't reached. The address is a hole until you get there. When you're done, the same
   code is also a disassembler, and it links each jump to its target.
7. **[T2] lists-with-a-hole** — A queue that adds at the end in constant time, because the
   end is a hole (SICP 3.3.2). `followed_by` joins two queues without walking through either. That
   rules out a queue made of two lists, and it's what a grammar rule does (05/02).
8. **[T3] groups** — `[a,a,b]` and `[[a,a],[b]]`, related in both directions.
9. **[T3] street-of-holes [payoff]** — A short street with six clues, and then five houses and
   fourteen clues. Start with a street made entirely of holes, and let each clue fill some in.
   *Uses 01, 03.*
10. **[T3] every-order [core] [payoff]** — Every way to interleave several threads' steps.
    Find the orders that lose money from a bank account, and check whether a log is possible.

| | First instinct | What it can't answer |
|---|---|---|
| 04 | One function to split, and one to join | Join, asked of the splitter ✔ |
| 05 | It works forward, so it's done | Which lists have length 3? It must say it can't, not run forever. Which lists are longer than `[a]`? |
| 06 | A table of labels first, then a second pass | Is there a program that jumps to line 9 of 2? It searches forever ✔ |
| 07 | Copy the list to add at the end | 2,000 additions within a work limit ✔, and joining two queues of 1,000 items in under 100 steps |
| 08 | A loop that remembers the current run | What was the original list? ✔ |
| 09 | Generate every street, then check the clues | The answer, within a work limit ✔ |
| 10 | Make a list of all orders first, and then look for this one | Could this log of 24 steps have happened? |

---

## Aspect 04 — Backtracking and Cut

**SICP:** 4.3
**Big idea:** Search is built in, so your job is to steer it: test early, stop when you're done,
and know what a cut throws away.
**Why it matters:** This is where Prolog programs get fast, and where they go wrong.
**Prerequisites:** Aspects 01–03.
**Vocabulary:** choice point, backtracking, generate and test, `between/3`, `findall/3`,
`\+`, `!`, `->`, `once/1`, green and red cuts.

1. **[T1] try-the-next** — Pythagorean triples without a limit. In Haskell's 06/07 that took a
   tree and `bfs`. With a search that's always `dfs`, which of the three numbers may be the
   endless choice?
2. **[T1] collect-answers** — Fill in `findall` to gather, count and take the best answer. Is
   `cheapest(tea)` true? It is, if `findall` shares the name with the question.
3. **[T1] multiple-dwelling [contrast]** — SICP 4.3.2's logic puzzle, solved in Haskell's 06/06.
   This time the rules have numbers: `breaks(Home, Rule)` says what's wrong with a home. So you can
   ask which rules the puzzle needs.
4. **[T2] test-early [payoff]** — A sorted list is a permutation that's in order. That
   sentence is a working program. It's fine for 5 items and hopeless for 12, until you move
   one test. A second program, which seats guests, has no special algorithm to escape to.
5. **[T2] not-proven** — `\+` with an unfilled hole gives wrong answers. Fix three rules by
   reordering or by using `dif`. In the third, `absent/2`, X may stay unknown.
6. **[T2] cut-the-rest** — Overlapping cases that leave choices behind. Add cuts that change
   the work done, but not the answers.
7. **[T2] cut-that-lies [payoff]** — A firewall where the first matching rule wins. With a cut it
   judges packets correctly, but asked "what gets in?" it misses some. Write it so both work.
8. **[T3] shortest-first [core] [payoff]** — A search that tries short answers before long
   ones. Solve the water jugs with it.
9. **[T3] shortest-program [payoff]** — Find the shortest instruction sequence that swaps
   two registers without a third. *Uses 08.*
10. **[T3] what-eve-can-read [core]** — Eve has overheard some locked messages and some keys.
    Work out everything she can open, and everything she can build. A key heard late opens a
    message heard early. *Uses 02/09.*

| | First instinct | What it can't answer |
|---|---|---|
| 04 | Insertion sort | The seating of 12 guests, within a work limit |
| 05 | `\+` means "not", so it can go anywhere | Which pets have no owner? ✔ |
| 06 | Cases like `else if`, each relying on the ones above | Is 95 *also* a low grade? ✔ |
| 07 | Return at the first match | What gets in? |
| 08 | Follow the first path, deeper and deeper | A maze with a loop ✔ |
| 09 | Work out the trick yourself | Other goals, and other instruction sets |
| 10 | Go through the messages once | A key that arrives after what it opens |

---

## Aspect 05 — Grammars That Run Both Ways

**SICP:** 4.3.2 (parsing natural language)
**Big idea:** A grammar is a relation between text and structure. So it parses, prints,
generates, and finishes your sentences.
**Why it matters:** Parsers, printers and autocomplete are usually three programs that have to
agree. In the Haskell module a law tied two of them together. Here they're one.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** DCG, `-->`, `phrase/2`, `{ }`, terminals, character codes, left recursion.

1. **[T1] first-grammar** — Complete a grammar for greetings, and list every sentence.
2. **[T1] under-the-arrow** — Work out which two arguments `-->` adds, and write the plain rules.
   It's 03/07's list with a hole, and it replaces Haskell's `String -> Maybe (a, String)`.
3. **[T1] names-and-numbers** — Conditions inside `{ }`. A name starts with a letter and goes on
   with letters and digits.
4. **[T2] finish-my-sentence [payoff]** — A grammar for commands. Give it half a line and a
   hole for the rest, and it lists what could come next. *Uses 03/02.*
5. **[T2] print-with-the-same-rules [payoff] [contrast]** — One grammar that parses *and*
   prints query strings. The obvious version prints forever. Find out why.
6. **[T2] minus-goes-left** — `8-3-2` is 3, not 7. The natural rule never ends. Write one
   that does. Haskell's `chainLeft` did this with a fold. This one also finds the signs that are
   missing from a text.
7. **[T2] two-readings [payoff]** — A checker and a fetcher read the same web address in
   different ways. Find the shortest address on which they disagree. *Uses 04/08.*
8. **[T3] assembler-and-back [payoff]** — A table of six machine instructions, assembled and
   disassembled by one grammar. Then write `hides`: which program contains another one, if you
   start reading at the wrong byte?
9. **[T3] message-notation [core]** — Read and print `{Na, A}pk(B)`. *Uses 02/09.*
10. **[T3] protocol-files [core]** — Whole files: steps, claims and comments, with the line
    number of the first mistake. *Uses 09.*

| | First instinct | What it can't answer |
|---|---|---|
| 04 | A parser that needs the whole line | What can come next? ✔ |
| 05 | Write a separate printer | Print, asked of the parser |
| 06 | Turn the rule straight into recursion | `8-3-2`: it says 7, or never ends. Which signs make 3? |
| 07 | Try some requests by hand, or random ones | The shortest one, for any two programs |
| 08 | A `switch` on each byte | The bytes for this program, and which programs hide a `ret` |
| 09 | Split the text at the commas | `{{Na, A}pk(B), C}k(A,S)` |
| 10 | Say "syntax error" | On which line? |

---

## Aspect 06 — State the Constraints

**SICP:** 3.3.5
**Big idea:** `X #= Y + 2` is a fact about two numbers, even when you know neither. State all
the facts first, and search last.
**Why it matters:** Arithmetic finally runs both ways. Students wrote a small solver in the Haskell
capstone. This is the closest thing here to a real SMT solver.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** CLP(FD), `#=`, `ins`, domain, propagation, `all_different`, `label`,
`labeling`, `#<==>`.

1. **[T1] arithmetic-both-ways** — Replace `is` in 03/05's length and sum. Now they run
   backward. Then SICP's Celsius and Fahrenheit, in whole numbers only.
2. **[T1] narrow-then-try** — The sum for `SEND + MORE = MONEY` is given, and its answers are
   nonsense. Add what everyone knows about such a puzzle. Then see how much Prolog knows before it
   tries a single digit.
3. **[T1] check-digit [payoff]** — Fill in the check for card numbers. The same code finds
   the check digit and a digit that can't be read. Then write `unnoticed`: which swapped neighbors
   does the check miss?
4. **[T2] run-length [contrast]** — `encode` and `decode` as one relation. *Uses 03/08.*
5. **[T2] sudoku [payoff]** — The rules of the game are the program.
6. **[T2] choose-well** — Place 24 queens. State what must hold for all of them before you
   place any, and then pick which one to try first.
7. **[T2] serial-keys [payoff]** — You're given the function that checks a serial number.
   Turn it into one that makes them. Its loop changes a variable ten times, and no library
   predicate does that.
8. **[T3] fit-the-formula [payoff]** — A shop won't explain its bulk discount, but you have some
   receipts. List every rule that explains them. Then find the next order to place, the one that
   tells the remaining rules apart.
9. **[T3] schedule [payoff]** — Tasks with lengths, dependencies and a limited number of
   machines. Find the earliest finish.
10. **[T3] time-windows [core]** — Events in order, each with an earliest time, a latest time or
    a maximum gap. Find the earliest schedule, or show that there's none.

| | First instinct | What it can't answer |
|---|---|---|
| 04 | Two functions | Decode, asked of the encoder |
| 05 | Fill cells one by one, and back up | A hard puzzle within a work limit, and "is there a second solution?" |
| 06 | Place a queen, check it, back up | 24 queens within a work limit ✔ |
| 07 | Loop over all keys | A 10-digit key within a work limit ✔ |
| 08 | Guess a rule that fits, and stop | Which *other* rules fit, and what would settle it? |
| 09 | Give each task to the first free machine | The best finish, when that isn't the best ✔ |
| 10 | Do each step as soon as you can | A schedule where step 1 must wait for step 2 ✔ |

---

## Aspect 07 — Programs as Data

**SICP:** 4.1, 4.4.4
**Big idea:** Rules are terms, so a program can read them. Prolog's interpreter in Prolog
is three clauses, and changing one gives you a new language.
**Why it matters:** Debuggers, explanations and sandboxes stop being products you wait
for.
**Prerequisites:** Aspects 01–05.
**Vocabulary:** goal, `call/N`, `clause/2`, `=..`, meta-interpreter, proof tree.

1. **[T1] goals-are-terms** — Put goals together from parts. Then write `mapped`, a `map` that
   takes a goal with two missing arguments. It has no direction, and it can even find a missing
   part of the goal.
2. **[T1] three-clauses** — Fill in the interpreter. When is `(A, B)` true, and where did Tiny's
   environment go?
3. **[T1] what-was-replaced** — Fill in search-and-replace for any term. Then give it the before
   and the after, and ask what was replaced by what.
4. **[T2] limit-the-depth [payoff]** — Add a depth limit. 01/07's rules now find their
   answers in *any* order, without being edited. *Uses 02.* From here on, the programs to run are
   in a `programs.pl` next to the exercise.
5. **[T2] why [core] [payoff]** — Return a proof tree with each answer, and explain a result
   from 01/10. *Uses 02.*
6. **[T2] unused-rules** — Which rules of an access policy did a year of requests never need?
   *Uses 05.*
7. **[T2] sandbox [payoff]** — Run a stranger's query, but only with goals from a list you
   trust.
8. **[T3] find-the-wrong-rule [payoff]** — A sort gives a wrong answer. Walk its proof tree,
   ask which steps are right, and name the faulty rule. *Uses 05.*
9. **[T3] programs-from-types [payoff] [contrast]** — Write rules that produce programs from
   types. They write all six functions from Haskell's 01/07, and find none for `a -> b`.
10. **[T3] wait-until-known [core]** — An interpreter that puts off goals about unfilled
    holes, and returns to them once something fills the hole.

| | First instinct | What it can't answer |
|---|---|---|
| 04 | A budget of steps, like a timeout | Which answers does an endless program have, up to this depth? |
| 05 | Log every call | Why? The log also has the attempts that failed |
| 06 | Coverage: mark each rule that's tried | Which rules did an answer *need*? |
| 07 | Check the whole query, and then run it | A name that's put together while the query runs |
| 08 | Blame the rule where the wrong answer came out | Which step below it went wrong? |
| 09 | Make programs, and type-check each | Is there one for `a -> b`? |
| 10 | Run the goals in the order in which they come | Goals that arrive in the wrong one |

---

## Aspect 08 — Searches That Finish

**SICP:** 4.4.3
**Big idea:** "No answer" only means something if the search was complete. Tables make
endless searches end, and small exhaustive checks show whether to believe them.
**Why it matters:** A tool that reports "nothing found" must be able to say what it
looked at.
**Prerequisites:** All earlier aspects.
**Vocabulary:** tabling, `:- table`, `tnot`, undefined, fixpoint, left recursion, state space,
symmetry, sound, complete.

1. **[T1] one-line-fix [payoff]** — Add one line. The rules now end on maps with round trips, in
   any order. So does the math book's definition of a group of friends. The starter has no blank,
   so that the tests first show what goes wrong: they run out of memory or time.
2. **[T1] natural-grammar** — 05/06's rule, written the obvious way and tabled. Now it ends, and
   reads `8-3-2` in two ways. Which side may repeat the rule's own name? `^` goes the other way.
3. **[T1] dead-code** — Fill in a rule for functions that nothing calls, directly or not. `\+` is
   safe here, because the table is finished first. Nobody says that `live` needs a table.
4. **[T2] cheapest-route [payoff]** — A table that keeps only the smallest cost. One of the fares
   is negative.
5. **[T2] neither-won-nor-lost [payoff]** — You win if you can move to a position where your
   opponent loses. That sentence is the program, even for games that can go round forever. For
   some positions the answer is neither yes nor no.
6. **[T2] points-to [payoff]** — Which objects can each pointer refer to? Four assignment
   rules that need each other's answers. The text doesn't say what the two with a `*` mean. The
   engine from the Clojure capstone can run the same rules.
7. **[T2] both-inside [payoff]** — Can two threads hold the lock at once? Find the order that
   breaks a naive lock, show that Peterson's algorithm has none, and find the one that breaks it
   after two of its lines are swapped. *Uses 04/08.*
8. **[T3] skip-equal-orders [core]** — Most interleavings differ only in ways that don't
   matter. Skip those, and show that no result is lost. *Uses 03/10.*
9. **[T3] every-small-case [core] [contrast]** — Compare a fast checker with a slow, obvious
   one on every small input, smallest first. Find the planted bug. *Uses 04/08.*
10. **[T3] small-attacker [core]** — Try every message Eve can build, up to a size limit,
    against a toy login protocol. It's slow and simple, and the capstone is checked against
    it. *Uses 03/10, 04/10.*

| | First instinct | What it can't answer |
|---|---|---|
| 04 | Dijkstra's algorithm | "From where can I get here for 150?", and a negative fare |
| 05 | Minimax that returns a boolean, and never visits a position twice | A game that can go round forever |
| 06 | Go through the assignments in order | Assignments that need a later one |
| 07 | Try the usual orders: one after the other, and in turns | How does the swapped version break? |
| 08 | Stop after the first 1,000 orders | Is any result missing? |
| 09 | A handful of examples | A bug that shows on one small input |
| 10 | Play back what was heard | An attack that needs a new message |

---

## Rules for writing the exercises

These replace the Clojure-specific parts of `COURSE_AUTHORING_SPEC.md`. Everything else
in the spec applies. Items marked ✔ were tried and work.

**Toolchain.** SWI-Prolog 11.0.4, and no other version. The student container is what fixes it, so
the exercises don't have to work with older ones. Everything the module needs ships with it. ✔

**Layout.** Everything is in the exercise's folder, without links: `PROBLEM.md`, `starter.pl`,
`test.pl`, `.solutions/solution.pl` and, from 04 on, `.solutions/old-way.pl`. Rules that the
student's code works on are in `programs.pl`. Import an earlier exercise with
`:- use_module(exercise(02/09)).`, and a file next to exercise 08/07 with
`exercise(08/07/programs)`. The module line names what the exercise must define.

**Tests.** The module has its own small test kit, `languages/prolog/course/kit.pl`, instead of
plunit. A test is a fact, `question(Label, Goal, Expected)`. The label is the question in English.
The comment above `question/3` in the kit lists what Expected can be. The kit runs each question
with a time limit, compares *all* answers, and shows the goal when it fails. `./check` and
`./ask` are the only commands that a student needs.

**Names.** Never ask for a predicate that the library already has. If a student hasn't written
`append/3`, Prolog quietly uses its own and the test passes. ✔ Ask for `joined/3` instead.

**Start tests with `-g`, never from an `:- initialization(...)` line in a file.** Such a goal
runs while the file is still loading, and time limits never fire there. ✔ This happened in both
10.0.2 and 11.0.4, even for `repeat, fail`.

**Don't use `library(time)`.** In 11.0.4, about one in 500 programs that used `call_with_time_limit`
froze at exit, because its thread can die while it holds a lock. ✔ `kit.pl` has its own `within/2`,
which didn't freeze in 5,000 runs.

**Limits.** The kit stops each question after 5 seconds. `./check` also runs with
`--stack-limit=128m`, so that runaway recursion fails in under a second instead of filling a
gigabyte. ✔ To test how much *work* a solution does, use `work(Steps, Expected)`. It counts
inferences, which don't depend on the machine. ✔

**Blanks.** Use `___`. To Prolog that's an ordinary variable, which matches anything, so an
unsolved starter could pass. The test kit turns any clause that contains one into an error that
names the line. ✔ It works for facts, rules, grammars and directives.

**Make the old way fail.** This is the most important rule here. Each T2 and T3 exercise has an
`old-way.pl` next to its solution: the best answer in the style that the student already knows,
which means correct, readable code. By now that style includes Clojure and Haskell, so some old
ways return `Nothing` (02/04), or add facts until nothing new appears (01/10). `gates.py` runs the
exercise's test on it, and requires two things. It passes at least one test, the ordinary question
it was written for, and it fails at least one other. Without the first condition, a broken old way
proves nothing. ✔ The first drafts of two tests let the old way through, so don't assume. ✔ If you
can't make it fail, change the exercise.

**Say it afterward.** `PROBLEM.md` doesn't warn about the old way, since running into it is the
lesson. A [payoff] exercise still opens with the cost in a language they know. It just doesn't say
that the same approach in Prolog will fail. Name the failing test after the question ("Which input
gives this output?"), so the failure explains itself. End `PROBLEM.md` with a section "After it
passes", which says in two or three sentences what changed in how the student had to think, and
points to `old-way.pl`.

**Settings need no background.** Explain any term from security, hardware or anywhere else in
a sentence or two where it first appears. If the hard part of an exercise is the setting and not
the idea, change the setting.

**Compare with `==`.** `=` fills holes, so `Result = [1,2|_]` passes when `Result` is empty. One
draft solution returned nothing at all, and its test passed. ✔ The kit compares with `=@=`, so
holes only match holes.

**Ask in every direction.** Test each direction that `PROBLEM.md` promises. For each, compare
*all* the answers, which also shows that the search ends. Sort them unless the order is the
lesson. For endless answers, use `take(N, X, List)`. ✔ If two arguments must share a hole, fill it
*after* the call. Filled in the call itself, it hides a solution that shares nothing. ✔ (02/10)

**Answers that are neither yes nor no.** An undecided position in 08/05 looks like an ordinary
success. The starter has a helper built on `call_delays/2` that tells the three apart. ✔

**Leftover choices.** They're fine, except where leaving none is the lesson (04/06). That test has
its own helper.

**Tables want all answers.** A tabled goal finds every answer before it gives the first. So a
tabled grammar can't print with 05/03's `number`, which can write 8 as 08, 008 and so on. ✔

**No lambdas (`>>`).** With `library(yall)` loaded, a lambda that used a variable from outside
didn't see its value, and gave a wrong answer without an error. ✔ Naming the variable
(`{C}/[X]>>...`) fixes it, but a small helper predicate is clearer.

**The occurs check.** `set_prolog_flag(occurs_check, true)` in one file changes every file
loaded with it. ✔ Exercises use `unify_with_occurs_check/2`. Only the capstone sets the flag.
Even then, `clause/2` ignores it, so an interpreter like 07/02 can still build a term that contains
itself. ✔ A search over such a term may not even stop at its time limit. Write `p(X, Y) :- X = Y.`
instead of `p(X, X).` in rules that an interpreter runs.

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
- `=..` can build a term only from a complete list. Going backward, call `same_length` first. ✔
  (07/03)
- A test helper that calls a goal keeps what the goal filled in, so the next check starts
  from the wrong place. Wrap it in `\+ \+`. ✔

**Prove that tests catch bugs.** The old way isn't the only mistake. As for Haskell, write the
mistakes that each exercise warns about, and check that the solution passes and that the starter
and every mistake fail. The mistakes are in `mistakes/`, one file for each aspect, and `gates.py`
has the same commands as Haskell's. Run it from the repo root with `swipl` 11.0.4 on your PATH. A
mistake must load without errors. In searches, also test that the *shortest* answer has the right
length. Two of the capstone's planted bugs still found an attack, just a longer one. ✔

---

## Left out on purpose

`assert` and `retract` as program state, Definite Clause Grammars with pushback, Constraint
Handling Rules, attributed variables, web and database libraries, threads, and other
logic languages (miniKanren, Mercury, Answer Set Programming). The module README should
list them under "Where to go next".

---

## End of aspects

After aspect 08, the student moves on to the capstone in `CAPSTONE.md`.
