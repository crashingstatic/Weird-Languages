# Paradigms Course: guide for agents

This repo is a hands-on course that teaches programming paradigms through
SICP-inspired exercises. The students are working engineers with a CS degree and about
three years of C-family experience. `README.md` explains the course to them. This file
is for agents working on the repo.

## Status

| Module | State |
|--------|-------|
| Clojure, `languages/clojure/` | Built: 8 aspects, 80 exercises, a capstone and a student devcontainer. Fix or extend it. Don't rebuild it. |
| Haskell, `languages/haskell/` | Built: 8 aspects, 80 exercises, a capstone and a student devcontainer. Fix or extend it. Don't rebuild it. |
| Prolog, `languages/prolog/` | Built: 8 aspects, 80 exercises, a capstone and a student devcontainer. Fix or extend it. Don't rebuild it. |
| Erlang, `languages/erlang/` | Built: 8 aspects, 80 exercises and a student devcontainer. Fix or extend them. Don't rebuild them. The capstone isn't built: `.bootstrap/erlang/CAPSTONE.md` is the plan, and the human checks it first. |

## Read before you work

| Task | Read |
|------|------|
| Anything under `languages/` | `.bootstrap/COURSE_AUTHORING_SPEC.md`, and `.bootstrap/COURSE_MAP.md` for text that students see |
| Add or change an exercise | Also `.bootstrap/skills/exercise-author/SKILL.md` |
| Write Clojure tests | Also `.bootstrap/skills/clojure-testing/SKILL.md` |
| Anything in Haskell | Also `.bootstrap/haskell/ASPECTS.md`. Its section "Rules for writing the exercises" replaces the Clojure-specific parts of the spec. |
| Anything in Prolog | Also `.bootstrap/prolog/ASPECTS.md`. Its section of the same name replaces those parts too. |
| Anything in Erlang | Also `.bootstrap/erlang/ASPECTS.md`. Its section of the same name replaces those parts too. |
| Work on a capstone | Also `.bootstrap/<language>/CAPSTONE.md` |
| Start a new module | `.bootstrap/CLAUDE.md` |

The files in `.bootstrap/skills/` don't load by themselves. Open them from those paths.

## Commands

```bash
cd languages/clojure
clojure -M:test                       # all tests; starters are unsolved, so most fail
clojure -M:test -n <test-namespace>   # one exercise

cd languages/clojure/capstone/.solutions/reference
clojure -M:test                       # capstone reference; everything passes

cd languages/haskell                  # setup: "Setting up" in its README.md
./check 01/03                         # one exercise
./check 01                            # one aspect; starters are unsolved, so all fail
./check --use-solutions 07/09         # with reference versions of the earlier exercises
./check --ghci 01/03                  # GHCi with an exercise loaded
./check capstone/3                    # one milestone of the capstone
./check --use-solutions --run capstone/programs/missing-check.txt   # the finished tool

cd languages/prolog                   # needs SWI-Prolog 11.0.4
./check 01/03                         # one exercise
./check 01                            # one aspect; starters are unsolved, so all fail
./check --solution 01                 # the reference solutions; everything passes
./check --use-solutions 07/09         # with reference versions of the earlier exercises
./ask 01/03                           # ask an exercise questions
./check --solution capstone           # the capstone's milestones; everything passes
./check --use-solutions --run capstone/protocols/ns.txt   # the finished tool

cd languages/erlang                  # needs Erlang/OTP 29
./check 01/03                         # one exercise
./check 01                            # one aspect; starters are unsolved, so all fail
./check --solution 01                 # the reference solutions; everything passes
./ask 01/03                           # try an exercise out in the shell

python3 .bootstrap/clojure/gates.py 01   # from the repo root: the three checks below
python3 .bootstrap/haskell/gates.py 01   # the same
python3 .bootstrap/haskell/gates.py capstone
python3 .bootstrap/prolog/gates.py 01    # the three checks, and that the old way fails
python3 .bootstrap/prolog/gates.py capstone
python3 .bootstrap/erlang/gates.py 01    # the same four checks
```

`gates.py 01 05 07` checks only those exercises. The scripts never change the real files. Clojure's
capstone has no gate script: try mistakes in a copy of its reference.

## Rules

- **One aspect at a time.** After each one, stop and ask the human to check it before
  starting the next.
- **Three checks for every exercise you add or change.** Its test passes on the solution,
  fails on the unmodified starter, and fails on a plausible mistake.
- **Puzzles, not exposition.** The student has to find the idea. Show notation, and give a term to
  search for instead of a recipe. See section 3 of the spec.
- **Tests check behavior.** Never read or search the student's source in a test. Every
  test needs a timeout.
- **Keep starters unsolved.** For Clojure and Haskell, `starter.*` and `test.*` in an exercise
  folder are links into `src/` and `test/`, so writing to one changes the real file. Try
  solutions in a temporary copy. For Prolog and Erlang, use `./check --file <your copy> 01/03`.
- **The modules are done in order:** Clojure, Haskell, Prolog, Erlang. Text takes the earlier ones as
  known and may refer to them. Tools stand alone: nothing that runs may need another module.
- **No forward references.** An exercise uses only what it, an earlier one, or an earlier module
  teaches.
- **Solutions stay visible** in `.solutions/`, committed to git.
- **Report what you ran.** Show real test output, and say what you didn't check.
- **Don't read `HUMAN_NOTES.md`.** It's for people only. `.claude/settings.json` blocks
  it too.
