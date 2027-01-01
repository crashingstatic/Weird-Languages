# Prolog Syllabus

8 aspects, 80 exercises and a capstone. Do them in order, because later aspects import code you
wrote in earlier ones. The texts also refer to the Clojure and Haskell modules.

There's no time estimate, because nobody has worked through this module yet.

## How the pieces fit together

Alice, Bob and Eve turn up in aspect 02 and don't leave. Each row is something you build once and
use again later.

| You build | In | It comes back in |
|-----------|----|------------------|
| `joined`, which joins and splits lists | 03/02 | 03/03, 03/04, 05/04 |
| Types for programs | 02/08 | 07/09, as an idea |
| Two players who send messages with holes in them | 02/09, 02/10 | capstone |
| Every order in which several players can act | 03/10 | 08/08, 08/10, capstone |
| Searches that try short answers first | 04/08 | 04/09, 05/07, 08/07, 08/09, capstone |
| What Eve can read, and what she can make | 04/10 | 08/10, capstone |
| Names and numbers, in text | 05/03 | 05/06, 08/02 |
| A notation for messages and protocols | 05/09, 05/10 | capstone |
| Schedules for events with time limits | 06/10 | capstone |
| An interpreter for Prolog | 07/02 | 07, capstone |
| Reasons for every answer | 07/05 | 07/06, 07/08, capstone |
| Goals that wait until they can be answered | 07/10 | capstone |
| A slow attacker who tries everything | 08/10 | capstone, to check the fast one |

If one of your earlier pieces doesn't work yet, `./check --use-solutions` swaps in the reference
version, so an old bug never blocks you.

---

## Aspect 01: Facts, Rules and Queries

**SICP:** 4.4.1

A program is a list of things that are true. A question with holes asks how to fill them, so one
rule answers many questions. You'll ask who can read a file, what someone can read, and which
machines an intruder could start from. You'll also meet rules that are true and never finish.

**Prerequisites:** The Clojure and Haskell modules.

---

## Aspect 02: Terms with Holes

**SICP:** 4.4.2, 4.4.4

`=` makes both sides the same, by filling in holes on either side. So data can have parts that
nobody knows yet. You'll build an adder and run it backward, write a type checker in three rules,
and describe what two people in a conversation can't know.

**Prerequisites:** Aspect 01.

---

## Aspect 03: Relations on Lists

**SICP:** 2.2, 3.3.2

A finished definition also runs in directions you didn't plan. The rule that joins lists also
splits them. You'll jump to addresses that don't exist yet, solve a puzzle on a street made of
holes, and find the order of steps that loses money.

**Prerequisites:** Aspects 01–02.

---

## Aspect 04: Backtracking and Cut

**SICP:** 4.3

Search is built in, so your job is to steer it: test early, try short answers first, and know what
a cut throws away. You'll find the shortest program that does a job, and work out what Eve can read
from what she has heard.

**Prerequisites:** Aspects 01–03.

---

## Aspect 05: Grammars That Run Both Ways

**SICP:** 4.3.2

A grammar relates text and meaning. One grammar reads, prints, and finishes your sentences. You'll
write an assembler that's also a disassembler, and ask for the shortest address on which two
programs disagree.

**Prerequisites:** Aspects 01–04.

---

## Aspect 06: State the Constraints

**SICP:** 3.3.5

State facts about numbers before you know the numbers, and search last. A function that checks
serial numbers now makes them. You'll solve sudokus, find every rule that explains some receipts,
and plan schedules.

**Prerequisites:** Aspects 01–04.

---

## Aspect 07: Programs as Data

**SICP:** 4.1, 4.4.4

An interpreter for Prolog in Prolog is three clauses long. Change one, and you have a language that
limits its depth, explains its answers, keeps strangers in a sandbox, or finds its own bugs.

**Prerequisites:** Aspects 01–05.

---

## Aspect 08: Searches That Finish

**SICP:** 4.4.3

"Nothing found" only means something if you've looked everywhere. One line makes endless searches
end. You'll analyze pointers and games, show that a lock is right, and write an attacker who tries
everything.

**Prerequisites:** All earlier aspects.

---

## Capstone: Protocol Breaker

Give it a security protocol, in the notation of a textbook, and it works out how to break it. It
finds the attack on Needham-Schroeder that was published 17 years after the protocol, in a few
milliseconds. It never lists the messages that an attacker could send, because it leaves holes in
them until something depends on one. It has eight milestones, and most of them start from something
you already wrote.

**Prerequisites:** All 8 aspects.
