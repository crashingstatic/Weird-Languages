# Exercise 04: Who Can Read It?

## What you're learning

In Java you'd need a method for each of these questions:

```java
boolean     canRead(User user, File file) { ... }  // may Ann read the plan?
List<User>  readersOf(File file)          { ... }  // who can read the plan?
List<File>  readableBy(User user)         { ... }  // what can Ann read?
```

Each one walks the same data in a different order, and all three must agree. If the rules for
access change, you change them in three places.

In Prolog you write down when it's *allowed*. **The caller decides what the question is, by
choosing where to put the holes.** Your Clojure engine could do that too. But there you wrote the
engine, and the tests had the rules. Now it's the other way around.

## The problem

A file can be read by

- its owner,
- everyone in a group that it's shared with, and
- every user, if it's public.

Write `can_read/2`. You'll want more than one rule.

Then ask it all three questions with `./ask 01/04`, and a fourth: `can_read(User, File)`.

## The interface

```prolog
can_read(?User, ?File)   % User may read File
```

`?` in front of an argument means that it can be known, or it can be a hole. You'll also see `+`
(the caller must know it) and `-` (it's part of the answer).

The facts are in the starter: `user/1`, `owner/2`, `in_group/2`, `shared_with/2` and `public/1`.

## Hints

- "Who can read the menu?" should list users. If Prolog answers with a hole, what does that say?
  (Kurt had one in 01/01.)

## Run the tests

From `languages/prolog/`:

```bash
./check 01/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/04`.

## After it passes

You wrote no loops and no lookups, and you never decided which argument is the input. That
decision belongs to whoever asks.

[.solutions/old-way.pl](.solutions/old-way.pl) looks reasonable to a Java developer: fetch a
record, then compare its fields. It works when everything is known. With a hole, there's nothing
to compare yet. Naming the same variable twice says "these are equal" without choosing who fills
it.
