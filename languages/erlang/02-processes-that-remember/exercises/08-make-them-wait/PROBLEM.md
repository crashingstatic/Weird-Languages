# Exercise 08: Make Them Wait

## What you're learning

If one part of a program makes work faster than another one can do it, the work piles up until the memory
is full. Somebody has to slow down. But who tells them?

## The problem

In Clojure's 06/08, you built a queue where whoever finds nothing waits until something comes. It had no
limit. Write one that has: a new queue gets the number of items that fit into it.

- Whoever takes an item from an empty queue waits until somebody adds one.
- Whoever adds an item to a full queue waits until somebody takes one. Then their item is in the queue.
- Items come out in the order in which people wanted to add them. And if several are waiting for an item,
  whoever came first gets the first one.
- Waiting is free. Nobody asks again and again whether it's time. While one process waits for the queue,
  neither of the two does anything.

## The interface

```erlang
new(Room)          % an empty queue for Room items: a process. Room is at least 1
add(Queue, Item)   % ok, once the item is in the queue
take(Queue)        % the oldest item
```

Search for: bounded buffer, back pressure.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/08`.
