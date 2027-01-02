# Aspect 02: Processes That Remember

## What this teaches

An Erlang program is made of processes, which run at the same time and share nothing. Each has its own
memory. They can only send each other messages. A process that answers one message after the other can keep
something in mind, and then it's the only one that knows it. Everybody else has to ask.

## Why it matters

Shared data is what makes threads hard. Clojure's atoms and Haskell's transactions make it safe to share.
Here, nothing is shared, so there are no locks, and no moment at which others could see a half-finished
change. What you have to think about instead is who owns what, and who waits for whom.

Nothing in this aspect crashes, unless you've made a mistake. What to do when a process dies comes in
aspect 04.

## SICP mapping

Section 3.1 is about objects with a state that changes, and 3.4 about what goes wrong when several things
happen at once. In 3.5.2, two endless streams are compared as far as needed, which is exercise 09.

## Prerequisites

[Aspect 01](../01-say-what-you-expect/).

## Vocabulary introduced

- **Process**: a function that runs on its own, at the same time as others. `spawn` starts one
- **Pid**: the address of a process. `self()` is your own
- **Message**: any value. `Pid ! Message` sends it, and doesn't wait
- **Mailbox**: where messages wait until the process takes them with `receive`
- **Owner**: the only process that knows a piece of state
- **Back pressure**: whoever is too fast has to wait for the others

## Exercises

01 to 03 bring the new notation, a piece at a time. After that, there's none.

1. **Take Turns:** two processes count to 10 together
2. **A Loop That Remembers:** a counter with an undo button, in a language where nothing can be changed
3. **Pass It On:** Bob doesn't know the answer, but he knows who does
4. **Two Cash Machines:** both want the last 100, at the same moment
5. **One Ticket Each:** Clojure's `swap!`, without its catch
6. **The Long Report:** it takes three minutes, and the shop is open
7. **A Thousand Games:** some of them never finish a move
8. **Make Them Wait:** a queue with room for a few items
9. **Two Walks at Once:** two functions that can't be paused
10. **Are We Done?** Work that creates more work

## When you're done

When you see a piece of state, you ask who owns it, and who decides about it. You can make somebody wait,
let somebody else answer, and say when many processes together are finished.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "The Hitchhiker's Guide to Concurrency" and
  "More On Multiprocessing"
- [Erlang Reference Manual](https://www.erlang.org/doc/system/reference_manual.html): "Processes"
- *Structure and Interpretation of Computer Programs*, sections 3.1 and 3.4
