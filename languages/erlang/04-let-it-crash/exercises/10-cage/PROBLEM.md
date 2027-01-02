# Exercise 10: Cage

## What you're learning

You can stop a function now, and read how it ended. Here you put both together, and make sure that
nothing is left over.

## Notation

`spawn_opt` is `spawn` with options. This starts a process that's monitored, and gets its turn only when
nobody important wants one:

```erlang
{Pid, Ref} = spawn_opt(fun() -> tidy_up() end, [monitor, {priority, low}])
```

Its documentation lists the others. `50_000_000` is the same number as `50000000`.

## The problem

Customers of a web service may write their own formulas. Your server runs them. Some never end, some eat
all the memory, and some start ten processes and forget them.

This is what it takes in C, without the error handling:

```c
pid_t child = fork();
if (child == 0) {
    setpgid(0, 0);                       // a group of its own, to find its children again
    setrlimit(RLIMIT_AS, &ten_megabytes);
    write_result(pipe, formula());
    exit(0);
}
if (!finished_within(child, 50))
    kill(-child, SIGKILL);               // the whole group, unless someone has left it
```

Each formula needs a process of the operating system, and a result that fits through a pipe. If one of its
children makes a group of its own, you never see it again. That's one reason why people use containers.

Write `run`. It runs a function with limits for time and memory, and says how it ended. **When `run`
returns, nothing that the function has started may go on**: no matter how it ended, who started it, and
whether that one is still there. The same is true if whoever called `run` is killed meanwhile.

## The interface

```erlang
run(Fun, #{time => Ms, memory => Bytes})
```

| Result | When |
|--------|------|
| `{ok, Value}` | `Fun` has returned `Value` |
| `{crashed, {Reason, Stack}}` | It has crashed. This is a report, as in 09, with `[]` for an unknown stack |
| `too_long` | Time was up |
| `too_big` | The process that runs `Fun` needed more memory than that |

If `Fun` kills its own process with `exit(self(), kill)`, `too_big` is fine. From outside, both look the
same.

Search for: `max_heap_size`, group leader.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/10`.
