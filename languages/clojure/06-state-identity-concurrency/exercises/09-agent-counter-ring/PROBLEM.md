# Exercise 09: Agent Counter Ring

## What you're learning

An agent can send work to another agent. Then nobody from the outside is in charge, and you have to
find out when it's over.

## The problem

Build a ring of `n` agents that pass a token on.

- Whoever gets the token adds 1 to `counter`, which is an atom, and passes the token to the next agent.
  After the last agent comes the first one again.
- Each agent's state is the number of times it has had the token.
- `start-token` gives the token to the first agent and lets it make `hops` stops. It returns when the
  token has come to rest.
- `visits` is how often each agent has had the token so far, in order.

## The interface

```clojure
(defn make-ring [n counter])
(defn start-token [ring hops])    ;; 0 hops is fine
(defn visits [ring])              ;; [2 2 1] after 5 hops in a ring of 3
```

## Hints

- `await` alone isn't enough here. It only waits for actions that were sent before you called it, and the
  later ones are sent by the agents themselves.
- Exercise 08 needed a way to wait for one event. So does this.
- If the test hangs, an action probably threw. Agents don't print exceptions. Look for one with
  `(agent-error a)`.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-09-agent-counter-ring-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_09_agent_counter_ring.clj`.
