# Clojure Aspects

The 8 aspects of the Clojure module, in order, with the 10-exercise progression for each.
SICP chapter mappings shown where the alignment is clear; mappings are guidance, not gospel.

Each aspect's exercises follow the scaffolding tier rule:
- **T1 (exercises 01–03):** fill-in-the-blank
- **T2 (exercises 04–07):** guided
- **T3 (exercises 08–10):** open

The first aspect ramps gentler than the others — exercise 01 of aspect 01 is the most
heavily scaffolded thing in the entire course.

---

## Aspect 01 — Functional Foundations

**SICP:** Chapter 1.1–1.2
**Big idea:** Programs as expressions that produce values, not statements that mutate state.
Functions are the primary unit of abstraction.
**Why it matters:** A C-family programmer's reflex is "what does this *do*?" A Lisp
programmer's reflex is "what does this *evaluate to*?" Until that switch flips, none of
the rest will land. Aspect 01 exists to flip it.
**Prerequisites:** None.
**Vocabulary introduced:** `def`, `let`, `defn`, `if`, `cond`, `fn`, basic arithmetic,
numeric tower basics.

**Exercises:**

1. **[T1] hello-values** — Fill in `def` forms: a number, a string, a first function, and the
   *values* of three expressions. Two of them differ from C. Heavy hand-holding in
   PROBLEM.md.
2. **[T1] let-binding** — Split seconds into hours, minutes and seconds without assigning to
   anything twice. Then work out what a function returns that remembers a name which is
   bound again later. Introduces lexical scope.
3. **[T1] absolute-value** — Fill in an `if`, fill in an expression in the place of a function
   (SICP 1.4), and write `clamp` without any conditional.
4. **[T2] basic-arithmetic-fns** — Implement `square`, `average`, `distance-2d` and
   `two-largest-squared` (SICP 1.3). No starter beyond signatures.
5. **[T2] newton-sqrt** — Implement square root via Newton's method (SICP 1.1.7). The given
   `good-enough?` uses a fixed distance, which fails for small and large numbers. The
   student finds that out and repairs it (SICP 1.7).
6. **[T2] power-recursive** — Implement `(power b n)` recursively, for any integer `n`. A
   negative `n` gives a ratio.
7. **[T2] gcd-euclid** — Work out Euclid's algorithm from a trace. Tests cover swapped
   arguments, identical inputs, negative numbers and zero.
8. **[T3] fast-power** — Implement `(fast-power b n)` in O(log n) (SICP 1.2.4). The test uses
   `n` = 10^12, so one step per multiplication fails, and so does calling itself twice
   for each half.
9. **[T3] fib-two-ways** — Implement `(fib-tree n)` (tree-recursive) and `(fib-iter n)`
   (linear iterative). Both must return correct values; the test for `fib-iter` includes
   n=80 to ensure it doesn't blow up.
10. **[T3] count-change** — SICP 1.2.2 coin-change problem. Open implementation. Test
    covers the SICP example (count of ways to change $1 in US coins = 292) plus edge
    cases.

---

## Aspect 02 — Higher-Order Functions and the Sequence Library

**SICP:** Chapter 1.3
**Big idea:** Functions are values. Functions take functions and return functions. The
sequence library (`map`, `filter`, `reduce`, `comp`, `partial`) is how Clojure programmers
express most computation that a C programmer would write as a `for` loop.
**Why it matters:** The for-loop reflex is the single biggest tell of a non-functional
programmer in a functional language. This aspect breaks that reflex by showing how every
common loop pattern decomposes into sequence operations, then has the student build the
sequence operations from scratch so they understand they're not magic.
**Prerequisites:** Aspect 01.
**Vocabulary introduced:** `map`, `filter`, `reduce`, `comp`, `partial`, anonymous
function shorthand `#()`.

**Exercises:**

1. **[T1] map-double** — Fill in a `map` call to double every element, and one over two lists that
   gives the differences between neighbors.
2. **[T1] filter-evens** — Fill in a `filter` call with a predicate, and one with a function that
   isn't a predicate (`identity`): what counts as true?
3. **[T1] reduce-sum** — Fill in `reduce` to sum and to count. The second one needs to know which
   argument is which.
4. **[T2] my-map** — Implement `map` from scratch using recursion. No use of the
   built-in `map`. Tests check laziness is not required.
5. **[T2] my-filter** — Implement `filter` with one `reduce` and without recursion. The result so
   far can be a collection.
6. **[T2] my-reduce** — Same for `reduce`. Tests cover the with-init and without-init
   arities.
7. **[T2] pipeline-with-comp** — `(active-order-total region)` returns a function from customer
   records to the sum of order totals of the active customers in that region. Built from
   `comp` and `partial`, without naming the customers.
8. **[T3] frequencies-from-scratch** — Implement Clojure's `frequencies` (returns a map
   from element → count). Cannot use `frequencies`. Tests cover empty input, single
   element, and a long input with ties.
9. **[T3] compose-many** — Implement `(compose-all fs)` that takes a sequence of
   one-arg functions and returns their right-to-left composition. Tests assert on
   identity (empty input) and a multi-step transform.
10. **[T3] running-stats** — Implement `(running-stats numbers)` that returns a sequence
    of `{:count n :sum s :mean m}` maps showing the running statistics through the
    input. Open implementation. The natural solution uses `reductions`. Hint absent.

---

## Aspect 03 — Recursion, Iteration, and `recur`

**SICP:** Chapter 1.2 (the Clojure-specific framing)
**Big idea:** Clojure runs on the JVM, which doesn't do general tail-call optimization.
`recur` is the workaround — it's a language-level "jump to the top of this function or
loop with new arguments" that gives you constant-stack iteration. Understanding when you
need `recur` and when you don't is essential.
**Why it matters:** In Scheme, a call in the last position costs no stack. In Clojure it
does, so a recursion over real input blows the stack. This
aspect makes the JVM constraint visible and gives the student the tools to work within it.
**Prerequisites:** Aspects 01, 02.
**Vocabulary introduced:** `loop`, `recur`, accumulator pattern, the difference between
linear-recursive and linear-iterative processes (SICP 1.2.1).

**Exercises:**

1. **[T1] convert-to-recur** — A naive recursive `factorial` is provided. Find out why `recur`
   doesn't fit into it, then fill in the `loop`/`recur` version. Tests go up to 10000!.
2. **[T1] tail-recur-sum** — Turn `alternating-sum`, `x1 - (x2 - (x3 - ...))`, into a `loop`. The
   move from 01 fails, because the order matters for `-`. It's a fold from the right, and
   Haskell 01/06 comes back to that.
3. **[T1] accumulator-pattern** — Fill in the initial value and the `recur` step of
   `digits->number` (Horner's method).
4. **[T2] my-reverse** — Implement `(my-reverse xs)` using `loop`/`recur`. Test asserts
   on small input AND a 100k-element input (would StackOverflow if done naively).
5. **[T2] my-length** — Count the elements, and find the length of the longest run of equal
   neighbors. Tests cover empty, one element, and 1M elements.
6. **[T2] my-nth** — Implement `(my-nth xs n)` with proper bounds checking, for a sequence that may
   never end. Throw on out-of-bounds. Tests cover negatives, beyond-end, exact-end.
7. **[T2] tree-sum** — Sum all numbers in a nested vector structure. This one is
   *naturally tree-recursive* and cannot be expressed with `recur` alone. The point: not
   every recursion can be flattened. Tests include a deeply nested structure.
8. **[T3] count-occurrences** — Count occurrences of a target value in a structure that can be
   100,000 levels deep. The student keeps the stack of unfinished branches, with
   `loop`/`recur`.
9. **[T3] my-flatten** — Implement `(my-flatten coll)`. Test against Clojure's built-in
   `flatten` for many inputs.
10. **[T3] vending-machine** — Implement a vending-machine state transition function as
    a `loop`/`recur` driver. Given an initial state and a sequence of inputs (insert
    coin, select item, refund), return the final state. Tests check several scenarios.

---

## Aspect 04 — Data and Abstraction

**SICP:** Chapter 2.1–2.2
**Big idea:** "Data > Functions > Macros." The Clojure community's strong preference is
to model the world as immutable data first, write small functions that transform it, and
reach for protocols/records/macros only when data isn't enough. The persistent collection
literals (vectors, maps, sets) are not afterthoughts — they're the substrate.
**Why it matters:** A Java programmer reaches for a class. A C programmer reaches for a
struct. A Clojure programmer reaches for a map. This shift — from "what is the noun?" to
"what is the shape of the data?" — is the single biggest day-to-day difference in how
Clojure code is written.
**Prerequisites:** Aspects 01, 02, 03.
**Vocabulary introduced:** vectors, maps, sets, keywords, `assoc`, `dissoc`, `update`,
`get`, `get-in`, `assoc-in`, `update-in`, destructuring (positional and associative),
`contains?`, `for`, sets as functions.

**Exercises:**

1. **[T1] person-map** — Fill in a `def` to bind a map representing a person, and greet a person
   who may have no name, without a conditional.
2. **[T1] assoc-update** — Fill in calls to `assoc` and `update`, and write `move-key`: the key may
   be missing, its value may be `nil`, and the two keys may be equal.
3. **[T1] destructure-args** — The bodies are finished. Fill in only the argument lists, one of
   them nested.
4. **[T2] point-2d-abstract** — Implement a 2D point that isn't a collection, so that only a
   function is left (SICP 2.1.3). The point: data abstraction barriers. Tests treat the
   point as opaque.
5. **[T2] rational-arithmetic** — SICP 2.1.1 rational number package. `make-rat`,
   `numer`, `denom`, `add-rat`, `mul-rat`, `equal-rat?`. Reduce to lowest terms.
6. **[T2] deck-of-cards** — Model a 52-card deck as data. Implement `make-deck`, `deal`,
   `cards-of-suit` and `missing-cards`, which returns a set.
7. **[T2] nested-update** — Given a map of teams to maps of player names to stats, write
   `update-in` from scratch for a path of any length, and use it to count a stat that may
   not be there yet.
8. **[T3] binary-tree-of-data** — Implement an immutable binary search tree as nested
   maps `{:value v :left t :right t}`. Functions: `bst-insert`, `bst-contains?`,
   `bst-in-order`. No protocols, no records — just nested maps. A test checks that the new
   tree shares the unchanged side with the old one.
9. **[T3] interval-arithmetic** — SICP 2.1.4 interval arithmetic package. `make-interval`,
   `add-interval`, `mul-interval`, `div-interval`, `width`. Dividing by an interval that
   contains zero must throw (SICP 2.10). No subtraction: Haskell 04/09 has it as new.
10. **[T3] inventory-system** — Open data-modeling exercise. Given a description of a
    small store inventory (items, quantities, prices, suppliers), design the data shape
    and implement operations: `add-stock`, `sell-item`, `low-stock-items`,
    `suppliers-to-call`, `total-value`. Test asserts on operation results, not data
    shape, so the student has freedom in design.

---

## Aspect 05 — Polymorphism and Protocols

**SICP:** Chapter 2.4–2.5 (generic operations, tagged data, dispatch)
**Big idea:** Polymorphism in Clojure comes in two flavors: **multimethods** (open
dispatch on any function of the arguments — totally flexible, slightly slower) and
**protocols** (dispatch on the type of the first argument, and nothing else — fast, and
any type can join later). They solve different problems and the student needs to know when
to use which.
**Why it matters:** A Java programmer's reflex is "make a class hierarchy." A Clojure
programmer's reflex is "what's the actual dispatch axis?" Sometimes it's type. Sometimes
it's a tag in the data. Sometimes it's a runtime computed value. Clojure separates the
*choice of dispatch axis* from the *implementation* — Java can't.
**Prerequisites:** Aspects 01–04.
**Vocabulary introduced:** `defmulti`, `defmethod`, `derive`, `isa?`, `defprotocol`,
`defrecord`, `extend-protocol`, `extend-type`, `reify`.

**Exercises:**

1. **[T1] multimethod-shape-area** — Two methods are there, and the dispatch function is
   blank. Fill it in, and add the triangle.
2. **[T1] defprotocol-greet** — `greet` works on a record, a plain string and `nil`
   (`extend-protocol`), and still refuses a number, so extending `Object` is no answer.
3. **[T1] defrecord-person** — `describe` an employee, then `anonymize` one. `dissoc` on a
   record's own field gives back a plain map, which has lost the protocol.
4. **[T2] shape-protocol** — `make-composite` and `scale` give back shapes without a record
   (`reify`). `scale` has to work on shapes that only the test knows.
   *Haskell 02/02 comes back to `make-composite`.*
5. **[T2] animal-multimethods** — A tree of species with `derive`. Penguins are birds, and
   they walk. The test derives new species and expects them to work.
6. **[T2] when-to-use-which** — A multimethod and a protocol render the same items. Then
   `render` gets a second argument, the format, and others must be able to add formats.
   Only one of the two can do that. When would the other one be better?
7. **[T2] expr-eval-multi** — `eval-expr` and `stringify` on expressions that are maps with
   an `:op`. The test adds an `:op` of its own, so a `case` fails.
8. **[T3] tree-visitor** — A given library with one operation and three types, which must
   stay as it is. Add an operation (`visit`, a result and a log) to its types, and a type
   (`Neg`) to both operations. This is the expression problem, and what the Visitor pattern
   is for.
9. **[T3] tagged-arithmetic** — SICP 2.4.3, data-directed programming: a table from
   operation and tags to functions, without `defmulti`. `install` gives back a new table.
10. **[T3] generic-arithmetic** — SICP 2.5.2: `add`, `mul`, `equ?` and `zero?` over
    integers, rationals and reals, with coercion. No operation may have a case for each
    pair of types.

---

## Aspect 06 — State, Identity, and Concurrency

**SICP:** Chapters 3.1 and 3.4
**Big idea:** Clojure's "value/identity/state" model: a *value* is immutable, an
*identity* is a logical entity that takes on different values over time, and *state* is
the value an identity has at a given moment. Atoms, refs, and agents are different
**reference types** for managing identity, each suited to a different concurrency story.
**Why it matters:** A Java programmer says "this counter has the value 5." A Clojure
programmer says "the counter identity currently refers to the immutable value 5; in a
moment it may refer to the immutable value 6." Values can't change, so nobody sees half an
update. But two steps are still two steps. What does an update tell you, and what can
happen right before and after it? Each exercise asks that in another way.
**Prerequisites:** Aspects 01–05.
**Vocabulary introduced:** `atom`, `swap!`, `swap-vals!`, `compare-and-set!`, `ref`,
`dosync`, `alter`, `agent`, `send`, `await`, `deref` / `@`, `promise`, `delay`, `locking`.

**Exercises:**

1. **[T1] atom-counter** — A counter, and `(record-high! best n)`, which needs one blank:
   `(swap! best ___ n)`.
2. **[T1] ref-balance** — The given `deposit` uses `alter` outside a transaction. The error
   message says what's missing.
3. **[T1] agent-logger** — Write `get-logs`, which gives every message that the calling
   thread has sent. The test keeps the agent busy first, so a bare `@logger` always fails.
4. **[T2] thread-safe-counter** — `next-id!` and `take-ids!` hand out numbers. Anybody who
   reads the atom before or after the `swap!` gives some of them out twice.
5. **[T2] bank-account** — `withdraw` must decide, update, and say what it did, as one step.
   The new balance alone doesn't tell.
6. **[T2] bank-transfer** — Two accounts, so refs and `dosync`. `total-balance` is read
   while transfers run, so it needs a transaction too. `transfer` gives `false` if there
   isn't enough. *Haskell 08/06 and Erlang 03/09 build on this one.*
7. **[T2] memoize-with-atom** — `f` runs once for each question, even if twenty threads ask
   at the same time, and a slow question doesn't hold up others. `swap!` may run its
   function several times. *Erlang 02/05 relies on that.*
8. **[T3] thread-safe-queue** — A queue in one atom. `dequeue` waits if the queue is empty,
   without polling. The trap is looking first and getting in line afterwards. *Haskell's
   `retry` (08/06) is the answer to this trouble.*
9. **[T3] agent-counter-ring** — A ring of agents that pass a token on. Each one counts its
   visits. Two traps: `await` doesn't cover what agents send to each other, and the last
   agent reports before its own state has changed.
10. **[T3] deadlock-and-fix** — A `transfer` with nested `locking` hangs. Repair it, and keep
    the locks: give the accounts an order. STM and one big lock fail the test.

**Tests.** A load test finds a race only now and then, above all on a busy machine. An atom
runs its validator inside every update, just before the new value goes in. So 05 and 08 use
a validator to let another thread in at exactly the wrong moment. 10 holds a lock while two
transfers get in line for it.

---

## Aspect 07 — Macros and Code-as-Data

**SICP:** Chapter 4 (metalinguistic abstraction, framing)
**Big idea:** Code is data. A Clojure program is a tree of lists, vectors, maps,
symbols, and literals. Macros are functions that take that tree and return a new tree,
which then gets evaluated. The macro system is the Lisp superpower — it lets you extend
the language itself. It is also dangerous and overused, and the most important lesson is
**when not to write a macro.**
**Why it matters:** C's preprocessor rewrites text, and Rust's macros rewrite tokens. Here a
program is made of the same lists and vectors that programs work on, and a macro is a
function on them. The temptation to use macros for things functions can do is
overwhelming, and resisting it is the actual lesson.
**Prerequisites:** Aspects 01–06.
**Vocabulary introduced:** `quote` / `'`, `unquote` / `~`, `unquote-splicing` / `~@`,
syntax-quote / `` ` ``, `defmacro`, `gensym`, `macroexpand`, `macroexpand-1`,
`macroexpand-all`, dynamic vars, `binding`.

**Exercises:**

Each exercise has one trap of its own.

1. **[T1] quote-and-unquote** — Four functions that give back code as data. Nothing is run.
   The last one builds a `let`, which needs `~` inside a vector.
2. **[T1] unless-macro** — An `if` with its answers swapped. First they try it as a
   function. *In Haskell 03/03, `myIf` is a function.*
3. **[T1] when-positive** — `(when-positive [n expr] body...)` gives the caller a name. The
   obvious template runs the expression twice.
4. **[T2] when-not-from-scratch** — A function `when-not-fn` decides, and the macro only
   wraps the body in a function. The test swaps `when-not-fn` with `with-redefs`.
   *Haskell 07/05–06 and the capstone's "thin macros" come back to this.*
5. **[T2] infix-macro** — `(infix 2 * 3 + 4 * 5 = 26)`: any length, precedence as in math,
   and left to right on the same level. The work belongs in a function from list to list.
6. **[T2] with-timing** — Gives back `:result` and `:elapsed-ms`. Has to work where the
   caller uses the names `start` and `result`. *Prolog 02/10 comes back to this.*
7. **[T2] cond-thread** — `cond->` from scratch. The obvious expansion copies the rest of
   the steps, so 13 steps don't compile.
8. **[T3] log-context** — A dynamic var and `binding`. One global atom with `try`/`finally`
   fails, because two threads are inside at the same time.
9. **[T3] state-machine-dsl** — `defstate-machine` turns a table into a function, and
   rejects a table that leads to a state without a row. That check is why it's a macro.
   Events that don't fit are ignored.
10. **[T3] when-not-to-write-a-macro** — A macro is given. (a) Write the function that does
    the same. (b) Find arguments for which the function is right and the macro isn't, as
    quoted data in `failing-args`. (c) Say in a comment why the macro is the wrong tool.
    No test checks (c), and PROBLEM.md says so.

---

## Aspect 08 — Building a Language: A Tiny Evaluator

**SICP:** Chapter 4.1 (the metacircular evaluator)
**Big idea:** Implement a small Scheme-like language in Clojure. By the end of this
aspect, the student has built `eval` and `apply`, has a working environment model with
proper lexical scoping, and understands what was happening under the hood the entire time
they were writing Clojure. This is where the course earns its "rewires your brain" claim.
**Why it matters:** Most programmers go their entire careers without writing an
interpreter for the language they're writing in. SICP's central pedagogical move is that
once you've done this, you understand evaluation and scoping at a level that nothing else
can teach you. The Clojure host language is a good substrate because the data
representations are so close to s-expressions you can read and write the AST as native
Clojure data.
**Prerequisites:** Aspects 01–07. This is the final aspect for a reason.
**Vocabulary introduced:** AST, environment model, lexical scope, closure, special form,
primitive procedure, REPL.

**Exercises:**

Exercises 07 to 10 get a whole evaluator, so nobody needs their own code from before. A frame
there prints as `#<frame>`, because a procedure's environment can contain the procedure.

1. **[T1] parse-atom** — The tokenizer and the parser are given. Fill in the questions that
   decide what a token is. `-` and `1+` are symbols.
2. **[T1] eval-self-evaluating** — Which values mean themselves? Numbers, strings, booleans,
   and `nil`.
3. **[T1] env-lookup** — `(lookup-var env name)` looks through a list of frames. Each frame is
   an atom with a map. A variable can be `false` or `nil`.
4. **[T2] extend-env-and-define** — `(extend-env env names values)` and
   `(define-var! env name value)`. A name that's defined outside afterwards has to be visible
   inside, so copying the outer names fails.
5. **[T2] if-and-quote** — `eval-if` and `eval-quote`. The branch that isn't chosen may be
   nonsense.
6. **[T2] primitive-procedures** — A table of primitives and `apply-primitive`. Then `and`,
   which can't be a primitive, so the student changes the evaluator.
7. **[T2] lambda-and-application** — `make-procedure` and `tiny-apply`, which gets no
   environment: the student finds out that a procedure has to keep one. After this exercise
   they have a working language.
8. **[T3] let-desugaring** — `let` and `let*` from code to code. The evaluator only calls the
   two functions. *Haskell 06/03 (`do`) refers to this.*
9. **[T3] closures-and-lexical-scope** — A given evaluator has dynamic scope. Two bug reports,
   one mistake. The student repairs it.
10. **[T3] tiny-repl** — `run-session` gets lines. An expression can end on a later line, and a
    line can hold several. A mistake in the program is still an error.

---

## End of aspects

After aspect 08, the student proceeds to the capstone (`clojure/CAPSTONE.md`), which
builds a mini-Datalog query engine using everything they've learned.
