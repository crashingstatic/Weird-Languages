# Exercise 04: The Self-Filling Dictionary

## What you're learning

A compiler meets the name `total` in line 3, and learns what it is in line 90. In Java you'd store
`null` for now, remember everyone who asked, and go back to tell them:

```java
Address a = table.get("total");          // null, so far
pending.add(new Fixup(instruction, a));  // to be patched later
```

Here you can hand out the answer right away. It's a hole, and **every copy of that hole is the
same hole**. When someone fills it in, everyone who has it has the value.

## The problem

A dictionary is a chain of entries. The end of the chain is a hole:

```prolog
entry(ann, 5551, entry(bob, 5552, _))
```

Write `look(Key, Dictionary, Value)`: the dictionary has Value under Key.

You need two rules. Either the first entry is the one, or it's for a different key and you look in
the rest. That's all. There's no rule for "the key is missing", because the end of the chain is
something that can still become an entry.

Try this in `./ask 02/04`, and read the answer closely:

```prolog
look(ann, D, 5551), look(bob, D, Bob), look(cat, D, 5553), Bob = 5552.
```

## The interface

```prolog
look(+Key, ?Dictionary, ?Value)
```

Each key has one value. Looking up `ann` with two different values must fail.

## Hints

- `dif` from 01/05 says that the first entry is for another key.
- An empty dictionary is just a hole. You don't need to create one.

## Run the tests

From `languages/prolog/`:

```bash
./check 02/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/04`.

## After it passes

You wrote a lookup, and it also inserts. You didn't write an update for the people who asked too
early, and they got their answer anyway. There's no moment when the dictionary is "finished". It
only gets fewer holes.

[.solutions/old-way.pl](.solutions/old-way.pl) returns `missing` when a key isn't there. That's an
answer, and an answer can't change later. A hole says "I don't know yet", which was the truth.
