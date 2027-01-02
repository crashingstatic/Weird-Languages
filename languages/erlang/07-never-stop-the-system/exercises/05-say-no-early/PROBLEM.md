# Exercise 05: Say No Early

## What you're learning

In 04, the one who made the work could wait. Customers can't be told to come later. They come when they
want, and sometimes there are too many of them.

## The problem

A help desk answers one question at a time, and each takes about a second. Whoever asks waits for ten
seconds at most, and then hangs up and asks somebody else. An answer after that reaches nobody.

Usually, there's one question per second. But today, for 100 seconds, there are two. After that, all is
back to normal. Here's what a normal server does with that, such as a thread pool in Java with its queue:

| Second | Questions in the queue | How old is the one that's answered now? | Who hears the answer? |
|--------|------------------------|------------------------------------------|-----------------------|
| 10 | 10 | 5 seconds | The customer |
| 50 | 50 | 25 seconds | Nobody |
| 100 | 100 | 50 seconds | Nobody |
| 200 | 100 | 100 seconds | Nobody |

The rush has been over for a long time. The server works as hard as it can, and hasn't helped anyone since
second 20. It won't recover until somebody restarts it, and that's what people do.

Write a server that helps as many customers as it can, all the time. If it can't help somebody, it says
`busy`, and it says so in time: a customer who knows it can go somewhere else.

- It works on one question at a time. More would only make each of them slower.
- Everybody gets one of the two answers. Nobody hears `busy` after more than 11 seconds.
- All times come from your clock (03/06). `Patience` is in milliseconds.

There's more than one good way. Most ways that look good on paper still give every answer a moment too
late. The test counts.

## The interface

```erlang
start(Clock, Work, Patience)   % a new help desk. Work(Question) is the answer, and takes about a second
ask(Desk, Question)            % {ok, Answer}, or busy. Desk is whatever start has returned
```

Search for: load shedding, CoDel, goodput.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/05`. There,
`a_day([{100, 2}, {100, 1}]).` shows what happens to each question.
