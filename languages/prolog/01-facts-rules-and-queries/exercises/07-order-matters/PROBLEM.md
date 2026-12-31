# Exercise 07: Order Matters

## What you're learning

A rule is a true statement, and the order of a true statement's parts shouldn't matter. In Prolog
it does.

Prolog takes the conditions from left to right, and the rules from top to bottom. If a rule starts
by asking a question like the one it's meant to answer, then answering *that* starts with another
one, and so on. Nothing false was said. It just never ends.

So a predicate has two readings. As a statement: **what is true?** As a search: **what gets tried
first?** You'll need both from now on.

## The problem

The rules in the starter are all correct, and most questions about them never finish. Run the test
and see.

**Fix them by changing the order only.** Don't add or remove a condition or a rule.

- `ancestor(A, D)`: A is a parent of D, or a parent of a parent, and so on.
- `inside(Thing, Box)`: Thing is in Box, directly or in another box.

The order also decides which answer comes first. "Who are Zoe's ancestors?" should start with her
parent, and go up from there. "What is the coin inside?" should start with the smallest box.

## The interface

```prolog
ancestor(?Ancestor, ?Descendant)
inside(?Thing, ?Box)
```

## Constraints

- Use the same rules and the same conditions as the starter. Only their order changes.

## Hints

- Follow `ancestor(A, zoe)` through the first rule by hand. What's the first question it asks?
- By the time a rule asks about itself, something should be known that wasn't known before.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/07`.

## After it passes

Every question about these facts now ends. That's not a property of the facts, or of the logic. It
depends on the order.

If someone were their own ancestor, no order would help. The search would go around the circle
forever, and so would `reachable` from exercise 06 on a map with round trips. Aspect 08 fixes that
with one line.

[.solutions/old-way.pl](.solutions/old-way.pl) treats this as style: put the simple case first,
like a good `if`. The first answer appears, so it looks fixed. Ask for *all* the answers, or for
one that doesn't exist, and it still never ends.
