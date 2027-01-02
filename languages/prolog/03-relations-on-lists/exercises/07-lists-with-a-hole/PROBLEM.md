# Exercise 07: Lists with a Hole

## What you're learning

To add something at the end of a linked list, you walk to the end and change the last pointer.
SICP does that in 3.3.2 with `set-cdr!`. The `PersistentQueue` from Clojure's 06/08 changes nothing.
It keeps the new items in a second collection.

There's a third way. Leave the end of the list open, and remember where the hole is:

```prolog
[a, b|Hole]-Hole
```

`-` has nothing to do with subtraction here. It just holds two things together, like a pair in
Haskell. You never change anything. **You find out more about a list that wasn't finished.**

## The problem

Write a queue:

- `empty_queue(Queue)`
- `add_last(X, Queue0, Queue)`: Queue is Queue0 with X at the end. It takes the same small number
  of steps for any size.
- `take_first(X, Queue0, Queue)`: X is the first item of Queue0, and Queue is the rest. An empty
  queue has no first item.
- `contents(Queue, List)`: the items as an ordinary list. This closes the queue.
- `followed_by(Queue1, Queue2, Queue)`: Queue has the items of Queue1, and then those of Queue2. It
  doesn't walk through either of them.

## The interface

```prolog
empty_queue(-Queue)
add_last(?X, +Queue0, -Queue)
take_first(?X, +Queue0, -Queue)
contents(+Queue, ?List)
followed_by(+Queue1, +Queue2, -Queue)
```

A queue is `Items-Hole`. The tests only use these five predicates, so they don't see that.

## Hints

- What does an empty queue look like, if it's a list with nothing in front of its hole?
- Try `take_first` on an empty queue.
- `\==` means "not identical right now".

## Run the tests

From `languages/prolog/`:

```bash
./check 03/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/07`.

## After it passes

This is called a *difference list*. `followed_by` is what a grammar does between two of its parts,
and you'll see that in 05/02.

[.solutions/old-way.pl](.solutions/old-way.pl) copies the list to add something behind it, as `++`
does in Haskell. The answers are the same, but 2,000 additions take over two million steps. A queue
made of two lists would be fast enough for that, and too slow for `followed_by`. You can only add to
your version once, by the way. The hole can't be filled in two different ways. Queues that are used
up as you go don't mind.
