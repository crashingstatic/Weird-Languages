# Exercise 10: Fresh Copies

## What you're learning

A script describes *any* conversation, and Bob may be in several at once. Each one needs its own
holes, or an answer in one conversation would fill in a value in another. Each one also needs its
own secrets.

When a script is written as a rule, Prolog gives you new holes every time you use the rule. But a
script can also be data: read from a file, or passed as an argument. Then there's only one of it,
with one set of holes. `copy_term(Term, Copy)` makes **the same term with new holes**.

## The problem

A *template* is `script(Run, Steps)`. `Run` is a hole that stands for the number of the
conversation. A secret that must be new each time is written `n(Name, Run)`, so it's a different
term in every run:

```prolog
script(Run, [recv(hello(Partner)), send(challenge(n(nb, Run), Partner))])
```

Write:

- `new_run(Template, Id, Steps)`: the steps of a new conversation, with the number Id. It must not
  touch the template.
- `new_runs(Template, Runs)`: two conversations at once, as `runs(Steps1, Steps2)`, numbered 1 and
  2.
- `alice_run(Id, Partner, Steps)` and `bob_run(Id, Steps)`: a run of Alice and one of Bob, from
  the scripts in 02/09. Alice's nonce is called `na` and Bob's is `nb`. Their names are `alice`
  and `bob`.

The starter imports your 02/09. If that isn't working yet, add `--use-solutions` and you'll get
the reference version of every earlier exercise:

```bash
./check --use-solutions 02/10
```

## The interface

```prolog
new_run(+Template, +Id, -Steps)
new_runs(+Template, -Runs)
alice_run(+Id, +Partner, -Steps)
bob_run(+Id, -Steps)
```

## Run the tests

From `languages/prolog/`:

```bash
./check 02/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/10`.

## After it passes

In most languages the question is whether two variables point to the same object. Here it's
whether two terms share a hole. It's the same kind of bug, and just as quiet.

[.solutions/old-way.pl](.solutions/old-way.pl) uses the template directly, as you'd call a
function twice. The first run is perfect. It also fills in the template, so there's nothing left
for the second.
