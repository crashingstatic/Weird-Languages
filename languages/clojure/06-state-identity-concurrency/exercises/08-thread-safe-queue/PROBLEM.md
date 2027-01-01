# Exercise 08: Thread-Safe Queue

## What you're learning

So far, whoever found nothing went away with `false` or `nil`. A worker that reads from a queue wants to
*wait*.

## The problem

Build a queue that many threads can use. It's one atom. What the atom holds is up to you.

- `enqueue` adds an item to the back and returns at once.
- `dequeue` takes the front item. If there's none, it waits until somebody adds one.
- `queue-size` is the number of items that nobody has taken yet.

Each item goes to exactly one caller, in order, and whoever has waited longest is served first. Items
are never `nil`.

Don't poll: a loop that sleeps and looks again isn't waiting. Java has classes for this. Leave them
alone, because you're building one.

## The interface

```clojure
(defn make-queue [])      ;; an atom
(defn enqueue [q item])
(defn dequeue [q])        ;; the front item. Waits if there's none
(defn queue-size [q])     ;; 0 for a new queue
```

## Hints

- `clojure.lang.PersistentQueue/EMPTY` is an immutable queue. `conj` adds to the back, `peek` reads the
  front, and `pop` drops it.
- Search for: clojure promise deliver.
- If a caller sometimes waits forever, ask what can happen between looking at the queue and starting to
  wait.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-08-thread-safe-queue-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_08_thread_safe_queue.clj`.
