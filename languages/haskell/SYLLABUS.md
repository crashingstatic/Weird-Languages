# Haskell Syllabus

8 aspects, 80 exercises and a capstone. Do them in order, after the Clojure module. Later
aspects import code you wrote in earlier ones.

**Time estimate:** 50–80 hours in total, the same as the Clojure module. That's a guess
until someone has worked through this one.

## How the pieces fit together

Each row is something you build once and use again later.

| You build | In | It comes back in |
|-----------|----|------------------|
| A store of named values | 01 | 02, 04, 07, capstone |
| A small language, and a way to run it | 02 | 04–07, capstone |
| A tree of choices, and ways to search it | 03 | 04, 06, 07, 08, capstone |
| Ranges of numbers | 03 | 04, capstone |
| One evaluator for numbers, ranges and unknowns | 04 | 05, 07, capstone |
| Random programs, for testing | 05 | 06, 07, capstone |
| A parser for the language | 06 | 07, capstone |
| A machine that decides what running a program means | 07 | capstone |
| Confirmed findings, and a pool of workers | 08 | capstone |

If one of your earlier pieces doesn't work yet, `./check --use-solutions` swaps in the
reference version, so an old bug never blocks you.

---

## Aspect 01: Programs as Equations

**SICP:** 1.1–1.3

A definition is an equation, so you can replace a call with its body and always get the
right answer. You've written recursive functions, `map` and `filter` in Clojure. Here you'll
write them as equations with patterns, see why `foldr` isn't `reduce`, and work out what
code must do from its type alone.

**Prerequisites:** The Clojure module.

---

## Aspect 02: Data That Can't Be Wrong

**SICP:** 2.1, 2.3

Describe exactly the values that make sense, and no others. The compiler then checks that
every function handles all of them. You'll redesign a C struct so that its impossible
states can't be written, and start the small language that runs through the module.

**Prerequisites:** Aspect 01.

---

## Aspect 03: Compute Only What's Needed

**SICP:** 3.5, 4.2

Writing down a value and computing it are separate events. So you can define something
endless, and let whoever uses it decide how much of it exists. In Clojure, some sequences
were lazy. Here, everything is. You'll also fix a program that this makes slower.

**Prerequisites:** Aspects 01–02.

---

## Aspect 04: Behavior Chosen by Type

**SICP:** 2.4–2.5

A type class connects a type to its behavior, and the compiler picks the behavior, even
from the type of the *result*. A Clojure protocol can't do that. You'll write one evaluator
that gives a number, a range of possible numbers or a formula, depending on what you ask
for.

**Prerequisites:** Aspects 01–03.

---

## Aspect 05: Laws, Not Examples

**SICP:** none

State what must be true for every input, and let the computer look for a counterexample
and shrink it. It's fuzzing with a specification, and purity makes it practical: a failing
input always fails again.

**Prerequisites:** Aspects 01–04.

---

## Aspect 06: Effects Are Values

**SICP:** 3.1 (as a contrast), 4.3

An action is an ordinary value that describes something to do. Failing, keeping state,
trying alternatives, parsing and I/O all combine through the same small interface. You'll
build several of these yourself, and then a parser for the language.

**Prerequisites:** Aspects 01–05.

---

## Aspect 07: One Program, Many Meanings

**SICP:** 4.1–4.3

Write a program against a list of capabilities, and let whoever runs it decide what they
do. The same code can then run normally, record coverage, or follow both sides of every
branch.

**Prerequisites:** Aspects 01–06.

---

## Aspect 08: Types as Guarantees

**SICP:** none

Types can record facts that don't exist at run time: this string was escaped, this door is
open, this bug was reproduced. Skip the step that makes the fact true, and the program
doesn't compile.

**Prerequisites:** Aspects 01–07.

---

## Capstone: Crash Finder

A small symbolic executor. Give it a program, and it works out which inputs make that
program crash, then runs the program on them to prove it. This is the idea behind tools
such as KLEE and angr. It has eight milestones, and most of them start from something you
already wrote.

**Prerequisites:** All 8 aspects.
