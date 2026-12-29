# Exercise 09: Agent Counter Ring

## What you're learning

Agents process messages in order on separate threads. A ring of agents passing
a token demonstrates message ordering and coordination via `send`.

## The problem

Build a ring of N agents:

- `make-ring` takes `n` (number of agents) and `counter` (an atom)
- `start-token` takes the ring and a number of `hops`
- Each hop: the current agent increments the counter atom, then sends the token
  to the next agent in the ring
- After all hops, `start-token` returns

## Hints

- `send` dispatches a function to an agent asynchronously.
- The token carries the remaining hop count.
- `await` is not enough here. It only waits for actions sent before you called
  it, and the later hops are sent by the agents themselves.
- Use a promise instead: `start-token` creates one with `(promise)`, the last hop
  calls `(deliver p true)`, and `@p` blocks until that happens. With 0 hops
  nothing would ever deliver it, so return right away.
- If the test hangs, an action probably threw. Agents don't print exceptions;
  look for one with `(agent-error a)`.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-09-agent-counter-ring-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_09_agent_counter_ring.clj`.
