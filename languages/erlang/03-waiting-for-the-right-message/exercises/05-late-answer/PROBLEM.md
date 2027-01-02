# Exercise 05: Late Answer

## What you're learning

Not every answer comes in time. This exercise is about what you do when it doesn't, and about what happens
after that.

## The problem

A shop asks a server for prices. If an answer takes more than 50 milliseconds, the page says "price
unknown", and that's fine.

One day, a customer buys a piano for 3 euros. The price of the tea had come too late, just when the program
had asked about the piano.

Somebody repairs that. Since then, all prices are right. But the program needs more memory from day to
day, and every question takes a little longer than the one before. Once a week, it has to be restarted.

Write both sides. The server works on one question at a time, so if one takes long, the others wait.
`ask` has to keep a promise: **it never returns the answer to another question, and it leaves nothing in
the mailbox of whoever calls it. Not now, and not later.**

## The interface

```erlang
start(Work)                 % a server, which answers each question with Work(Question)
ask(Server, Question, Ms)   % {ok, Answer}, or too_late if there's none within Ms milliseconds
```

Search for: Erlang process alias. There's also a way with nothing but what you know.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/05`.
