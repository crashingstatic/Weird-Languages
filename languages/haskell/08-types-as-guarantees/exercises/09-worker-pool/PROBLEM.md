# Exercise 09: Worker Pool

## What you're learning

A crawler, a build system and a fuzzer all have the same shape. There's a queue of jobs, and
a few workers take jobs from it. A job can lead to more jobs, such as the links on a page.

Starting is easy. The hard part is **stopping at the right moment**. An empty queue doesn't
mean that the work is over, because somebody may still be busy, and about to add ten more
jobs. Workers that go home too early leave you with one worker for the rest of the night.
Workers that never go home leave you with a program that hangs.

The queue that you built in Clojure (06/08) waits until somebody adds an item. That's too
patient here. Once the work is over, nobody ever will.

With locks, this takes a lot of care about who signals whom. With `STM` you write down *when*
the work is over, and wait for that.

## The problem

Write `pool`. It takes the number of workers, a function that does one job, and the first
jobs. The function gives the new jobs that came out of this one, and any results.

- Every job is done exactly once, including the new ones.
- Up to `workers` jobs are done at the same time, and never more.
- A worker that finds nothing to do waits, as long as another one could still add jobs.
- `pool` gives all the results once everything is done. They can be in any order.

You can assume that there's at least one worker, and that no job fails with an exception.

Before you write any code, finish this sentence: "The work is over when ...". What do the
workers have to share, so that you can check that in one transaction?

## The interface

```haskell
pool :: Int -> (job -> IO ([job], [result])) -> [job] -> IO [result]
```

| Function | What it does |
|---|---|
| `forkIO action` | do some I/O in a new thread |
| `newTVarIO x` | make a new shared variable |
| `atomically transaction` | run a transaction |
| `check condition` | wait until this is true: `retry` if it's False |
| `replicateM_ n action` | do something `n` times |

If a test says "deadlock", GHC has noticed that a thread is waiting for a variable that
nobody can change anymore.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex09WorkerPool.hs`.
