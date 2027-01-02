# Exercise 06: Find the Sick One

## What you're learning

"The system is slow, and it needs more memory every day." Nobody can repeat it on their own machine. In
Java, you'd write all heap memory to a file, a few gigabytes, and the program stands still meanwhile. The
file says what there is, but not who keeps it, because all threads share the heap. And a list of what all
threads are doing finds two that wait for each other's lock, but not two that wait for each other's answer.

Here, each process has its own memory, and its own life. So you can examine them one by one.

## The problem

A system has a thousand `gen_server` processes. You can't change them, and you can't stop them. Some of
them may be sick:

| Answer | What's wrong |
|--------|--------------|
| `loops` | It works all the time and never waits for anything. All the others are at rest right now |
| `leaks` | It has more than a hundred times as much memory as most of the others |
| `{waits_for, Other}` | It's part of a circle: it waits for an answer from `Other`, who waits, too |

In a circle, each waits for an answer from the next one, and the last one for the first. There can be two
of them, or more. None of them will ever go on.

Be careful with the healthy ones:

- Whoever waits for an answer from somebody who's only slow isn't sick.
- Whoever waits for somebody in a circle, and isn't part of the circle, isn't sick either. They'd be fine if
  the circle were gone.
- Some watch another process with `monitor`, and aren't waiting for an answer.
- Some of the processes in the list may have ended. They're past caring.

You can assume that nobody monitors more than one process. That includes the monitor that `gen_server:call`
needs, which you know from 05/04.

What does a process look like when it waits for an answer? Look at one before you write anything. In
`./ask 07/06`, `#{ann := Ann} = circle([ann, ben])` starts two who wait for each other.

## The interface

```erlang
sick(Pids)   % [{Pid, loops | leaks | {waits_for, Other}}], in any order
```

Search for: `process_info`, `current_stacktrace`, wait-for graph.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/06`.
