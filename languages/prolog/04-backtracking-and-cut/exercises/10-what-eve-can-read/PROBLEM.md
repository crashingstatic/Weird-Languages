# Exercise 10: What Eve Can Read

## What you're learning

Alice and Bob have been talking, and Eve has a copy of every message. Some are locked. Some of the
keys were sent inside other messages, because that's how real protocols hand out keys.

So what does Eve know? You can't answer that by looking at the messages one by one. **What she can
open depends on what she's already opened**, and a key that arrives today opens a message from
last week.

## The problem

Messages are the terms from 02/09, with one addition. A lock can also be a secret that both sides
share:

| Term | Meaning | Eve can open it |
|------|---------|---------|
| `pair(X, Y)` | X and Y together | always |
| `enc(M, pk(Person))` | locked for Person | only if Person is `eve` |
| `enc(M, Key)` | locked with a shared secret. Key can be any other term. | if she can build Key |

Everyone knows all names (they're atoms), and every `pk(Person)`. Everything else, like `n(na, 1)`
or `k(session)`, is known only to those who have seen it. Write:

- `opened(Heard, Known)`: Known is a list with all messages in Heard, and everything that Eve can
  take out of them.
- `readable(Heard, Message)`: Message is one of those.
- `can_make(Heard, Message)`: Eve can build Message. She can use what she knows, put two things
  into a pair, and lock anything that she can build with any key that she can build.

Every message is fully known here: there are no holes. All three must always end.

## The interface

```prolog
opened(+Heard, -Known)
readable(+Heard, ?Message)
can_make(+Heard, +Message)
```

## Hints

- The engine in your Clojure capstone always ended, because rules could only repeat values that were
  in the facts. Which of the things that Eve can do are like that, and which aren't?
- A key like `pair(n(na, 1), n(nb, 1))` is never sent in one piece. She may still be able to build
  it.
- `atom(X)` succeeds if X is an atom.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/10`.

## After it passes

You described one step of learning, and repeated it until nothing new came out. The order of the
messages never mattered. What she can *open* comes to an end. What she can *build* doesn't, so you
only check it when somebody asks.

[.solutions/old-way.pl](.solutions/old-way.pl) goes through the messages once, and opens each with
what's known at that point. In a test with a few messages in a sensible order it finds everything.
It misses the key that comes too late. If you were Alice, this program would tell you that your
secret is safe.
