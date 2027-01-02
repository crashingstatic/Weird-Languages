---
name: clojure-testing
description: Use this skill whenever writing or modifying Clojure test files (clojure.test) for the Paradigms Course, especially exercise tests under languages/clojure/. Covers clojure.test idioms, test namespace conventions, timeout patterns for tests that might infinite-loop, testing pure functions vs. stateful code (atoms/refs), testing macros (both expansion and runtime behavior), testing exceptions, testing output side-effects, and how to run a single test file from the command line. Use this skill any time you are about to write a deftest, an is, or invoke clojure -M:test.
---

# Clojure Testing

This skill covers Clojure-specific testing patterns for the Paradigms Course.
Use it together with the `exercise-author` skill, which encodes the
write→test→verify workflow this skill's idioms slot into.

## Project setup assumptions

The Clojure module uses `deps.edn` (Clojure CLI) rather than Leiningen for
the student container. The `:test` alias is configured to run
`clojure.test` via `cognitect-labs/test-runner`. A typical invocation from
the module root:

```bash
cd languages/clojure
clojure -M:test
```

To run a single test namespace:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-05-newton-sqrt-test
```

## Test namespace conventions

For exercise file:
```
01-functional-foundations/exercises/05-newton-sqrt/starter.clj
```
Namespace:
```clojure
(ns clojure-course.functional-foundations.ex-05-newton-sqrt)
```

Test file:
```
01-functional-foundations/exercises/05-newton-sqrt/test.clj
```
Namespace (note `-test` suffix):
```clojure
(ns clojure-course.functional-foundations.ex-05-newton-sqrt-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.functional-foundations.ex-05-newton-sqrt :as sut]))

(use-fixtures :each (timeout-after 10000))
```

`sut` = "system under test", a Clojure community convention. Use it.

## Basic deftest structure

```clojure
(deftest sqrt-test
  (testing "exact squares"
    (is (close? 2.0 (sut/sqrt 4)))
    (is (close? 4.0 (sut/sqrt 16))))
  (testing "non-square positives"
    (is (close? 1.41421356 (sut/sqrt 2))))
  (testing "edge cases"
    (is (close? 0.0 (sut/sqrt 0)))))
```

## Floating-point comparisons

Never assert exact float equality on computed results. Define a helper or
use a tolerance check:

```clojure
(defn close? [a b]
  (< (Math/abs (- a b)) 1e-6))
```

For the SICP Newton's method exercise, `1e-6` tolerance is fine. Tighten or
loosen depending on the algorithm.

## Testing exceptions

```clojure
(is (thrown? ArithmeticException (sut/divide 1 0)))
(is (thrown-with-msg? clojure.lang.ExceptionInfo #"negative" (sut/sqrt -1)))
```

The starter stub `(throw (ex-info "not implemented" {}))` throws
`clojure.lang.ExceptionInfo`. So `(is (close? 4.0 (sut/sqrt 16)))` against
the starter will produce an error (not a failure), satisfying the
starter-fail gate.

## Testing output side-effects

```clojure
(deftest greet-test
  (is (= "Hello, world!\n"
         (with-out-str (sut/greet "world")))))
```

`with-out-str` captures everything written to `*out*`. Use it for any
exercise where the function's purpose is to print.

## Testing functions that mutate atoms/refs

Construct a fresh state object inside the test, don't share state across
tests:

```clojure
(deftest counter-test
  (let [c (sut/make-counter)]
    (is (= 0 @c))
    (sut/inc-counter! c)
    (sut/inc-counter! c)
    (is (= 2 @c))))
```

If the exercise mandates a global atom (rare, but happens in early state
exercises), reset it explicitly:

```clojure
(use-fixtures :each
  (fn [t]
    (reset! sut/the-atom 0)
    (t)))
```

## Testing concurrency exercises (aspect 06)

A concurrency test must fail for the bug the exercise is about. Checking only
the final state is enough when the bug leaves permanent damage, like a counter
that loses updates:

```clojure
(deftest thread-safe-counter-test
  (let [c (sut/make-counter)
        n 1000]
    (->> (repeatedly n #(future (sut/inc-counter! c)))
         doall
         (run! deref))
    (is (= n @c))))
```

`doall` materializes the lazy seq before deref, so all futures launch
before any blocking begins.

It is not enough for bugs that heal or hide by the time the threads finish:

- **Broken for a moment, then fine.** A transfer that isn't atomic loses money
  mid-transfer, but the total is right again at the end. Read the invariant while
  the transfers run, and check every reading.
- **Rarely hit.** One quick call per future hardly ever overlaps with another. Use
  a few threads that each loop thousands of times over the same small resource,
  such as an account that covers only one withdrawal.
- **Never finishes.** `(deref f 5000 :timeout)` returns `:timeout` on a deadlock.
  If the test ignores that value, deadlocked code passes. Assert on it.

Working examples, in the same order: `ex_06_bank_transfer_test.clj`,
`ex_05_bank_account_test.clj` and `ex_10_deadlock_and_fix_test.clj`.

Then prove it, in addition to the two usual gates: write the buggy version the
exercise warns about and run the test against it at least 10 times, each in a
fresh JVM. It must fail every time. Run the solution as many times; it must never
fail. Do this one run at a time on an otherwise idle machine with 2 or more CPUs:
threads starved of CPU rarely overlap, so the bug can slip through.

## Testing macros (aspect 07)

A macro test must verify TWO things:

1. The macro expands to the right shape.
2. The expanded code runs and produces the right result.

```clojure
(deftest unless-test
  (testing "expansion shape"
    (is (= '(if (clojure.core/not true) :a :b)
           (macroexpand-1 '(sut/unless true :a :b)))))
  (testing "runtime behavior"
    (is (= :a (sut/unless false :a :b)))
    (is (= :b (sut/unless true  :a :b)))))
```

For hygiene tests, write a deliberately tricky case where the caller has a
local with the same name as a symbol the macro internally uses. A
non-hygienic macro will break. Test that case explicitly — that's the lesson.

## Timeouts (CRITICAL)

A student's incorrect implementation might infinite-loop. Tests that don't
guard against this will hang the entire test suite.

### Every test file: the shared fixture

```clojure
(ns clojure-course.functional-foundations.ex-05-newton-sqrt-test
  (:require [clojure.test :refer [deftest is testing use-fixtures]]
            [clojure-course.test-timeout :refer [timeout-after]]
            [clojure-course.functional-foundations.ex-05-newton-sqrt :as sut]))

(use-fixtures :each (timeout-after 10000))
```

A `deftest` still running after 10 seconds is reported as a failure, and the rest
of the suite carries on. The capstone is its own project, so it has a copy in
`datalog.test-timeout`.

Don't write your own version that throws from the fixture. `clojure.test` doesn't
catch exceptions from fixtures, so the whole run stops and no later test runs.

### One call with a tighter limit

When speed is the point, such as O(log n) versus O(n), time that call as well:

```clojure
(defn- within [ms f & args]
  (let [fut (future (apply f args))
        result (deref fut ms ::timeout)]
    (when (= result ::timeout)
      (future-cancel fut)
      (throw (ex-info "test timed out" {:ms ms})))
    result))

(deftest fib-test
  (is (= 55 (within 1000 sut/fib 10))))
```

Throwing is fine here because it happens inside `is`. Give the fixture a limit
longer than all the inner ones added together (existing files use 30000), or it
will cut them off.

For aspect 08 interpreter tests and the capstone milestone-7 recursive
rules tests, timeouts are mandatory — student infinite loops are common
enough that the test suite must catch them rather than hang.

## Running tests programmatically (for the verify gate)

The `exercise-author` skill requires running tests against both the
solution and the starter. The standard mechanic:

```bash
cd languages/clojure
STARTER=src/clojure_course/<aspect>/ex_NN_<slug>.clj
SOLUTION=NN-<aspect>/exercises/NN-<slug>/.solutions/solution.clj
cp "$STARTER" /tmp/starter.bak.clj
cp "$SOLUTION" "$STARTER"
clojure -M:test -n 'clojure-course.<aspect>.ex-NN-slug-test'   # → must PASS
cp /tmp/starter.bak.clj "$STARTER"
clojure -M:test -n 'clojure-course.<aspect>.ex-NN-slug-test'   # → must FAIL
```

This is closer to what the student will actually do (the starter is the file
the test loads) than playing tricks with `load-file`.

## Test output you should capture

For the `exercise-author` write-up, capture exactly this from each run:

Solution gate (PASS):
```
Testing clojure-course.functional-foundations.ex-05-newton-sqrt-test
Ran 1 test containing 4 assertions.
0 failures, 0 errors.
```

Starter gate (FAIL, expected):
```
Testing clojure-course.functional-foundations.ex-05-newton-sqrt-test
ERROR in (sqrt-test) (ex_05_newton_sqrt.clj:6)
clojure.lang.ExceptionInfo: not implemented
Ran 1 test containing 4 assertions.
0 failures, 1 errors.
```

## Where to read more

- `clojure.test` API: https://clojuredocs.org/clojure.test
- `cognitect-labs/test-runner`: https://github.com/cognitect-labs/test-runner
- Stuart Sierra on testing: https://stuartsierra.com/2016/05/19/clojure-test-runners
