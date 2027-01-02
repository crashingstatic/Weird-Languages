# Aspect 06: State, Identity, and Concurrency

## What this teaches

Clojure's model separates three ideas that most languages conflate:

- A **value** is immutable — the number 5, the map `{:a 1}`.
- An **identity** is a logical entity that takes on different values over time.
- **State** is the value an identity has at a given moment.

Reference types manage identity. Each is suited to a different concurrency story:

| Reference | Coordination | Concurrency model |
|-----------|-------------|-------------------|
| `atom` | Uncoordinated, synchronous | Single identity, CAS retry |
| `ref` | Coordinated, synchronous | Multiple identities, STM transactions |
| `agent` | Uncoordinated, asynchronous | Single identity, message queue |

## Why it matters

A Java programmer says "this counter has the value 5." A Clojure programmer says
"the counter identity currently refers to the immutable value 5; in a moment it
may refer to the immutable value 6." This sounds like word games until you've
debugged a race condition. Values can't change, so nobody ever sees half an
update. But two steps are still two steps, and the exercises show where that
hurts.

Transactions come back in the Haskell module. There, a transaction can also wait.

## SICP mapping

Chapters 3.1 and 3.4: assignment, local state and concurrency. The environment
model (3.2) comes in aspect 08.

## Prerequisites

Aspects 01–05.

## Vocabulary introduced

| Term | What it is |
|------|-----------|
| `atom` | A reference to one value; updated with `swap!` |
| `swap!` | Applies a function to an atom's value, as one step. It may call your function more than once |
| `swap-vals!` | Like `swap!`, but gives you the old value and the new one |
| `compare-and-set!` | Changes an atom only if it still holds the value that you expect |
| `ref` | A reference that can change together with others, in a transaction |
| `dosync` | Starts a transaction |
| `alter` | Updates a ref inside a transaction |
| `agent` | A reference that is updated later, on another thread |
| `send` | Puts an update in an agent's queue |
| `await` | Waits until an agent is done with what this thread has sent so far |
| `deref` / `@` | Reads the current value of any reference |
| `promise` / `deliver` | A value that another thread fills in once. `@p` waits for it |
| `delay` | Work that's done when somebody first asks for it, and only once |
| `locking` | Holds the lock of an object while its body runs, like Java's `synchronized` |

Worth knowing, but no exercise needs them: `reset!` sets an atom without looking at the old value,
`commute` is an `alter` for updates whose order doesn't matter, and `send-off` is a `send` for actions
that wait for a disk or a network.

## Exercises

1. **Atom Counter** — keep a counter and a high score
2. **Ref Balance** — repair a deposit
3. **Agent Logger** — read a log that's still being written
4. **Thread-Safe Counter** — give everybody a different number
5. **Bank Account** — never pay out more than there is
6. **Bank Transfer** — move money while somebody adds it up
7. **Memoize with Atom** — compute an answer once, no matter who asks
8. **Thread-Safe Queue** — a queue whose readers wait
9. **Agent Counter Ring** — pass a token around a ring, and find out when it's over
10. **Deadlock and Fix** — a transfer that hangs

## When you're done

You should be able to:

- Choose between atoms, refs, and agents for a given problem.
- Write correct concurrent code without explicit locks, and repair code with them.
- Say what an update tells you about the old value, and what it doesn't.
- Explain what a transaction does for you that you have to do yourself with locks.
- Wait for something without asking again and again.

## Where to go deeper

- SICP 3.1 and 3.4 (assignment, concurrency)
- Clojure Reference: [Atoms](https://clojure.org/reference/atoms)
- Clojure Reference: [Refs and Transactions](https://clojure.org/reference/refs)
- Clojure Reference: [Agents](https://clojure.org/reference/agents)

## Run all tests for this aspect

```bash
clojure -M:test -r 'clojure-course\.state-identity-concurrency\..*'
```

Or run a single exercise:

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-01-atom-counter-test
```
