# Exercise 08: Urgent First

## What you're learning

You've waited for the right message, and for the right time. Now there are 10,000 messages, and all of
them are right.

## The problem

A print shop has a worker, which does one job after the other. Usually, many are waiting.

On Friday evening, somebody adds 10,000 letters, and then sees the mistake on the first page. They press
*stop*. The worker prints on until Sunday, and then it stops.

Build a better one:

- `add` is for ordinary jobs, and `urgent` for those that go first. Otherwise, the order is that in which
  the jobs came.
- `stop` counts from the moment it arrives. The job that's being done is finished, and no other is begun.
- Nobody who adds a job has to wait, and no job ever gets lost. `stop` says which ones haven't been done.

## The interface

```erlang
start(Work)           % the pid of a worker. It calls Work(Job) for each job
add(Worker, Job)      % ok, at once
urgent(Worker, Job)   % ok, at once. This job is done before all ordinary ones
stop(Worker)          % the jobs that weren't done, in the order in which they'd have been done
```

After `stop` has returned, the worker is gone.

Search for: priority queue, selective receive.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/08`.
