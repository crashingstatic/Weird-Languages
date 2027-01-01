# Exercise 10: Wait Until It's Known

## What you're learning

Someone gives you three lines, and they're all true:

```prolog
Total is Price + Tax,
Tax is Price // 5,
Price is 100
```

Prolog runs them from top to bottom, and raises an error at the first. Haskell wouldn't. In the
spreadsheet from 03/08, you asked for the total, and it worked out the tax first. But there, every
cell had a formula.

A hole has none. In the capstone, Eve's messages have holes in them, and **you don't know which hole
will get filled first**. A question about something unknown has endless answers, so you shouldn't
ask it yet. But you mustn't forget it, either.

## The problem

Write an interpreter that has a list of goals to do, and always picks one that it *can* do.

`solve_waiting(Module, Goals, Waiting)`: solve the Goals with the rules in Module. As long as
there's a goal that doesn't have to wait, take one and solve it. If a rule is used, its conditions
become new goals. When all goals that are left have to wait, you're done, and Waiting is the list
of these.

Which goals have to wait? The module says so, with a predicate `waits_for`. **A goal has to wait
as long as there's an X with `Module:waits_for(Goal, X)`, and X is a hole.** Look at
[programs.pl](programs.pl) for two examples.

```
?- solve_waiting(programs, [Total is Price + Tax, Tax is Price // 5, Price is 100], Waiting).
Total = 120, Tax = 20, Price = 100, Waiting = [].

?- solve_waiting(programs, [can_make(pair(na, X))], Waiting).
Waiting = [can_make(X)].
```

If a goal fails, go back, as Prolog always does. There may be another rule.

## The interface

```prolog
solve_waiting(+Module, +Goals, -Waiting)
```

`rule` and `built_in` come from 07/02.

## Hints

- `select(Goal, Goals, Others)` takes any goal out of a list.
- Which of the goals you take doesn't matter for the answers. Which *rule* you take does. So where
  can you use `->`, and where not?
- `var(X)` succeeds while X is a hole.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/10`.

## After it passes

The order in which you write something down, and the order in which it's done, are now two
different things. Your answer can have goals left in it, and that's not a failure. "Eve needs X,
for any X" is the best answer there is, and `dif` and `#=` have been giving you answers like that
all along.

[.solutions/old-way.pl](.solutions/old-way.pl) does the goals in the order that it gets. It would
be fine if everybody put them in the right one. To do that, you'd have to know the answer first.
