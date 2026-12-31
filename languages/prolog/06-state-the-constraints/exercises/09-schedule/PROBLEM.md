# Exercise 09: Schedule

## What you're learning

Some jobs, two machines, and one question: when are we done? The usual program gives the next job
to the first machine that's free. That's simple and fast, and it's often wrong: three short jobs
in the wrong place can cost you an hour. To do better you'd have to look into a book on
scheduling, find out that your problem is hard, and write a search with good shortcuts.

Or you say what a plan is, and that you'd like the shortest.

## The problem

A job is `job(Name, Hours, After)`. It takes Hours, and it can only start when all jobs in the
list `After` are done.

Write `plan(Jobs, Machines, Starts, End)`:

- Starts is a list of `Name-Start`, in the order of the Jobs. The first job can start at 0.
- At most `Machines` jobs run at the same time.
- End is the time when the last job is done. The first answer has the smallest possible End.

If End is already known, the question is whether you can make it by then.

`cumulative(Tasks, [limit(Machines)])` says that never more than `Machines` tasks run at the same
time. A task is `task(Start, Hours, Stop, 1, _)`, and the 1 is the number of machines that it
needs. `labeling([min(End)], Numbers)` finds the smallest End first.

## The interface

```prolog
plan(+Jobs, +Machines, ?Starts, ?End)
```

## Hints

- What's the latest time at which it could possibly be over? You need a limit for the numbers.
- "It's all done at End" is a statement about every job.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/09`.

## After it passes

You stated what a plan is and what you'd like to be small. There's no rule for which job goes
first.

[.solutions/old-way.pl](.solutions/old-way.pl) gives each job to the first free machine. It always
finds a plan, and often the best one. When it doesn't, it doesn't say so. Ask yours for a plan
that ends one hour earlier, and it says no. That's worth something, too: it means you can stop
looking.
