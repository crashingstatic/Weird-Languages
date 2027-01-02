# Exercise 01: Pick What You Need

## What you're learning

A mailbox with one message in it is easy. In this exercise, it's full of things that somebody else has
ordered.

## Notation

Nothing new, but there's something to find out. What happens to a message that doesn't fit any clause of
a `receive`? The shell in `./ask` is a process, too, so you can send messages to yourself:

```
1> self() ! {letter, bob}, self() ! {bill, 12}, self() ! {letter, ann}.
2> receive {bill, Amount} -> Amount end.
3> flush().
```

`flush` shows everything that's still in the shell's mailbox, and empties it. Guess first.

## The problem

A workshop builds bikes. For each order, three parts arrive:

```erlang
{frame, 7, red}   {wheels, 7, 28}   {saddle, 7, leather}      % 7 is the number of the order
```

They come from three suppliers, in any sequence, and mixed with the parts for other orders. The
workshop has no shelf. Your program can't put a part aside for later, and it can't send one back.

- `build` is told which order to build.
- `next` takes the order whose frame comes first, whichever it is.

Both use `finish`, which asks for the wheels first, and then for the saddle. What if the saddle has come
before the wheels?

## The interface

```erlang
build(Number)   % {bike, red, 28, leather}, once all parts of this order are there
next()          % {7, {bike, red, 28, leather}}, where 7 is the order's number
```

## Run the tests

From `languages/erlang/`:

```bash
./check 03/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/01`.
