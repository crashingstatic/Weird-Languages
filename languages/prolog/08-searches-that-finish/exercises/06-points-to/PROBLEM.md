# Exercise 06: What Can It Point To?

## What you're learning

You'd like to know whether `*p = 0` can overwrite `x`. That depends on what `p` can point to,
which depends on every assignment in the program, and on what *those* pointers can point to. Every
compiler has an analysis for this, and so does every tool that looks for memory errors. It's
usually a worklist, a graph with sets on its nodes, and a few thousand lines.

The definition has four sentences, one for each kind of assignment. **They need each other's
answers, in circles**, and you know by now that this isn't your problem.

## The problem

Write `points_to(Statements, P, X)`: after some run of these statements, P can hold the address of
X. The statements can run in any order, and as often as they like, as if they were in a loop with
many ifs.

| C | Statement | P can point to X if |
|---|-----------|---------------------|
| `p = &x;` | `address(P, X)` | always |
| `p = q;` | `copy(P, Q)` | Q can point to X |
| `p = *q;` | `load(P, Q)` | ? |
| `*q = r;` | `store(Q, R)` | ? |

The last two are for you. What do they do in C?

## The interface

```prolog
points_to(+Statements, ?P, ?X)
```

## Run the tests

From `languages/prolog/`:

```bash
./check 08/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/06`.

## After it passes

You wrote the definition, and it runs. Published pointer analyses really are written in this way, in
Datalog. Your own engine from the Clojure module can run these rules, too. This is `p = *q`:

```clojure
[(points-to ?p ?x) [?p :load ?q] (points-to ?q ?r) (points-to ?r ?x)]
```

[.solutions/old-way.pl](.solutions/old-way.pl) goes through the statements from top to bottom, like
the program would. It only sees what was known when it came by. With a loop around it until nothing
changes, it would be right. That loop is milestone 7 of your Datalog engine, and here it's what a
table is.
