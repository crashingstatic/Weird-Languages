# Erlang Syllabus

8 aspects, 80 exercises and a capstone. Aspect 01 is ready. The others are planned, and may still
change. Do them in order, because later aspects use code that you wrote in earlier ones.

There's no time estimate, because nobody has worked through this module yet.

---

## Aspect 01: Say What You Expect

**SICP:** 1.1.6, 1.2.1, 2.2, 3.5.3

`=` is a claim that two things match. If it's false, the program stops right there, with the
evidence. You'll say what you expect and nothing about the rest, undo changes without undoing
anything, and cut bytes from a network into messages.

**Prerequisites:** The Prolog module, and the two before it.

---

## Aspect 02: Processes That Remember (planned)

**SICP:** 3.1, 3.4, 3.5.2

State is an argument of a function that never returns. It belongs to one process, and everybody
else has to ask. That replaces locks.

**Prerequisites:** Aspect 01.

---

## Aspect 03: Waiting for the Right Message (planned)

**SICP:** 3.4.1, 3.4.2

A mailbox isn't a queue that you have to work through. You say what you're waiting for, and
everything else stays where it is. This is also where time enters, and with it answers that are
late, endless or never come.

**Prerequisites:** Aspects 01–02.

---

## Aspect 04: Let It Crash (planned)

**SICP:** none

If something impossible happened, you don't know what else is wrong. So don't go on. Die, and let
someone decide who still has a clean state.

**Prerequisites:** Aspects 01–03.

---

## Aspect 05: Write the Hard Part Once (planned)

**SICP:** 1.3, 2.4.3, 3.1.1

Split every server in two. One half knows about processes, messages and failure, and is written
once. The other is plain functions from a state to a state.

**Prerequisites:** Aspects 01–04.

---

## Aspect 06: Programs That Repair Themselves (planned)

**SICP:** none

Decide in advance who restarts whom, and what may be lost. Recovery is the shape of the program,
and not code inside the parts that fail.

**Prerequisites:** Aspects 01–05.

---

## Aspect 07: Never Stop the System (planned)

**SICP:** none

A system that runs for years gets too much work, hides its problems, and needs changes. It can't
stop for any of that.

**Prerequisites:** Aspects 01–06.

---

## Aspect 08: More Than One Machine (planned)

**SICP:** 3.4.2

From here, a slow machine and a dead one look the same. Every design for several machines starts
from that.

**Prerequisites:** Aspects 01–07.

---

## Capstone: Carry On (planned)

An engine for programs that must finish, and the cluster that it runs on. A program asks an airline
and two hotels, waits three days for an answer, and pays. Meanwhile, machines die, messages get
lost, and the cluster is replaced under it. In the end there's one seat, one room and one bill, or
nothing at all.
