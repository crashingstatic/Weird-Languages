# Paradigms Course Bootstrap

This directory holds what's needed to author the Paradigms Course with Claude Code
agents: the spec, a brief for each language, skills and prompts.

## Status

- **v1, Clojure: built.** All 8 aspects (80 exercises), the capstone and the student
  devcontainer exist. **Don't run the Phase 1–4 prompts for Clojure again.** They would
  rebuild what's already there. Fix or extend the existing files.
- **v2, Haskell: built.** All 8 aspects (80 exercises), the capstone and the student
  devcontainer exist. See "Haskell" below.
- **v3, Prolog: built.** All 8 aspects (80 exercises), the capstone and the student
  devcontainer exist. See "Prolog" below.
- **v4, Erlang: built, without its capstone.** All 8 aspects (80 exercises) and the student
  devcontainer exist. The human hasn't checked aspects 02–08 yet. The capstone, a system that stays
  up while its machines fail, is planned in `erlang/CAPSTONE.md`. The human checks the plan first.
- **Bug hunt: on hold.** `BUG_HUNT.md` is a design for optional material: security holes that are
  unique to each language, in one service per language. The human has approved the format, and wants
  to build it once all languages have been fleshed out. Don't start before the human says so.

## What's in here

```
.bootstrap/
├── CLAUDE.md                           # this file
├── COURSE_AUTHORING_SPEC.md            # canonical project contract — agents read this first
├── COURSE_MAP.md                       # the order of the modules, what students know by then, and how to refer to it
├── skills/
│   ├── paradigm-course-spec/           # directory layout, file conventions, scaffolding tiers
│   ├── exercise-author/                # the write→test→verify loop
│   └── clojure-testing/                # Clojure-specific test idioms
├── clojure/
│   ├── ASPECTS.md                      # all 8 aspects with 10-exercise progressions
│   ├── CAPSTONE.md                     # mini-Datalog spec (8 milestones)
│   ├── gates.py                        # checks each exercise's solution, starter and mistakes
│   └── mistakes/                       # wrong answers the tests must reject
├── haskell/
│   ├── ASPECTS.md                      # goals, all 8 aspects, Haskell authoring rules
│   ├── CAPSTONE.md                     # mini symbolic executor spec (8 milestones)
│   ├── gates.py                        # checks each exercise's solution, starter and mistakes
│   └── mistakes/                       # wrong answers the tests must reject
├── prolog/
│   ├── ASPECTS.md                      # goals, all 8 aspects, Prolog authoring rules
│   ├── CAPSTONE.md                     # protocol attack finder spec (8 milestones)
│   ├── gates.py                        # checks each exercise's solution, starter, old way and mistakes
│   ├── mistakes/                       # wrong answers the tests must reject
│   ├── brute.py                        # an independent attack finder, slow and simple
│   └── compare.pl                      # compares the capstone's reference with it
├── erlang/
│   ├── ASPECTS.md                      # goals, all 8 aspects, authoring rules
│   ├── CAPSTONE.md                     # the plan for a system that stays up (12 milestones), not built
│   ├── gates.py                        # checks each exercise's solution, starter, old way and mistakes
│   ├── mistakes/                       # wrong answers the tests must reject
│   └── prototype/                      # the code behind the ✔ marks; the capstone's part is still needed
├── BUG_HUNT.md                         # on hold: security holes that are unique to each language
├── bug-hunt/                           # its experiments
└── agent-prompts/                      # written for Clojure; kept as a record
    ├── PHASE-1-scaffolding.md
    ├── PHASE-2-aspect-authoring.md
    ├── PHASE-3-capstone.md
    └── PHASE-4-student-devcontainer.md
```

Two files for the human are in the repo root: `BOOTSTRAP.md` (one-time setup) and
`VERIFICATION_CHECKLIST.md` (checks to run after each aspect or phase).

## How a module gets built

1. **Scaffolding:** the project skeleton, toolchain and test runner.
2. **Aspects, one at a time, in order.** After each one, the human runs the
   **Per-aspect checklist** in `VERIFICATION_CHECKLIST.md`. Don't start aspect N+1
   until the human has approved aspect N.
3. **Capstone:** the reference first, then the starter.
4. **Student devcontainer,** with a smoke test.

## Design constraints these files encode

- **Order:** students do Clojure, Haskell, Prolog and Erlang in this order. Text relies on the
  earlier modules. Tools don't. `COURSE_MAP.md` has the details.
- **Audience:** undergrad CS + ~3 years C-family experience. No babying.
- **SICP alignment:** aspects track SICP chapters where the mapping is natural.
  A capstone is not another evaluator (Clojure's aspect 8 already is one).
- **Scaffolding tiers:** every aspect has 10 exercises split into three
  tiers — **T1** (01–03, fill-in-the-blank), **T2** (04–07, guided), **T3**
  (08–10, open). Help decreases monotonically.
- **Tests verify behavior, not source.** Test files import the student's
  module and assert on results. Tests that grep source are forbidden.
- **Solutions visible** in `.solutions/` subdirectories — checked in, not
  gitignored, not encrypted. Soft signal to students that they exist.
- **Per-language student devcontainer** is a deliverable artifact built and
  smoke-tested last. Agents do **not** author inside it. They install the
  language's tooling directly in their own environment.

## Haskell

It is not a copy-paste of Clojure, because the languages teach different things.
`haskell/ASPECTS.md` has a section of authoring rules that replaces the
Clojure-specific parts of the spec.

## Prolog

Its theme is a contrast with Haskell: Haskell declares what values are, and Prolog declares
what relations hold. Six exercises marked `[contrast]` make that concrete. Like Haskell's,
`prolog/ASPECTS.md` has authoring rules that replace the Clojure-specific parts of the spec.
Read its notes on tests, blanks, names and `==` first. The module has its own layout and test
kit, and doesn't share either with Haskell.

Prolog has a fourth check for every T2 and T3 exercise: a good solution in the style that
students already know (`old-way.pl`) must answer the ordinary question and still fail the test.
That's how the module makes them think differently instead of only showing them how.
