# Exercise 01: Go to the Data

## What you're learning

`spawn` can start a process on another machine, and a message gets there as if it were next door:

```erlang
Me = self(),
spawn(Machine, fun() -> Me ! {hello_from, node()} end)
```

`node()` is the name of the machine that runs this code. A machine is called a **node** in Erlang, and its
name is an atom, such as `'library@berlin'`.

## The problem

A long text is spread over three machines. Each of them keeps its part in its own memory, where
`persistent_term:get(text)` finds it.

Somebody has written three functions for it. Two of them give the right answer, but the network is the
slow part here, and they send megabytes through it. A few hundred bytes are enough. The third function
sends little, and is wrong.

Repair all three. Each needs one small change, and `on` is fine as it is.

What exactly goes to the other machine, when a fun does?

## The interface

```erlang
words(Machines)                       % how many words all of them have together
most(Machines)                        % the machine that has the most words
favorite(Machines, User, Favorites)   % how often User's favorite word occurs, on all of them together
```

Here, a machine is simulated by a second Erlang on your own computer. Nothing in your code is different
because of that.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/01
```

Change the code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/01`.
