# Exercise 01: Cause of Death

## What you're learning

If a thread of a Java program dies, its last words go to the console, and the rest of the program knows
nothing. In Erlang, one process can watch another, and it's told when that one ends.

## Notation

```
1> Pid = spawn(fun() -> receive _ -> exit(bored) end end).
2> Ref = monitor(process, Pid).
3> Pid ! hello.
4> receive Message -> Message end.
{'DOWN',#Ref<0.1184.2.77>,process,<0.95.0>,bored}
```

- `exit(Reason)` ends the process that calls it.
- `monitor(process, Pid)` watches a process, and returns a reference. When the process ends, you get one
  message with that reference. Its last value is the reason.
- `'DOWN'` has quotes because an atom can't begin with a capital letter otherwise, as in Prolog.

Most processes never call `exit`. They end anyway, and there's always a reason.

## The problem

Five processes. Say what became of each:

| Answer | What happened |
|--------|---------------|
| `done` | It had nothing more to do |
| `{crashed, What}` | It crashed. `What` says why, and doesn't say where |
| `killed` | Somebody called `exit(Pid, kill)` |
| `already_gone` | It had ended before you asked. You're too late to find out more |
| `at_work` | It's still there, after you've waited for a while |

Someone who says `at_work` doesn't care what happens later. They don't want to hear about it, either.

What does each `'DOWN'` message look like? Nobody tells you here. Start such processes in `./ask`, and
look. `hd([])` is a crash.

## The interface

```erlang
fate(Pid, Ms)   % one of the five answers. Waits for Ms milliseconds at most
```

Search for: `monitor`, `demonitor`.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/01`.
