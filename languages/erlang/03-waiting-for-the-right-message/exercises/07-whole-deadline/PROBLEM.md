# Exercise 07: Whole Deadline

## What you're learning

From here on, everything that's about time uses your clock.

## The problem

In 2009, somebody published a small program that could block large web servers. It needed one computer
and a slow line, and it sent hardly anything. The servers did have a time limit, and it worked as it was
meant to. Still, they waited for hours. How?

You're writing a server that can't be blocked like that. A connection is a process, and it gets a request
line by line. An empty line is the end:

```erlang
{line, "GET /index.html"}
{line, "Host: example.org"}
{line, ""}
```

`read` runs in that process. It waits for one request, and for `Ms` milliseconds at most.

The same connection can bring a second request, and a third. Each has its own `Ms` milliseconds, which
begin when `read` is called. So `read` must clean up after itself: the time of the last request must not
disturb the next one.

## The interface

```erlang
read(Clock, Ms)   % {ok, Lines}, without the empty one, or too_late
```

What happens to the lines of a request that's too late doesn't matter, because the connection is closed
then.

Search for: Slowloris, deadline propagation.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/07
```

This one uses your 03/06. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 03/07`.
