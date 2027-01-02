# Exercise 08: Break the Cache

## What you're learning

Some bugs need several steps in the right order: open, write, close, open again, crash.
Nobody writes that test by hand, because you'd have to know the bug first.

**Model-based testing** finds them. You write a second version that's too simple to be
wrong, however slow it is. Then you run random sequences of operations on both, and compare
the answers.

In a language with mutable objects, you'd have to reset both caches before every try, and
shrinking would repeat the setup hundreds of times. Here a sequence of operations is a list,
and a run is a function call.

## The problem

`clockedCache` in the starter keeps the two entries that were used last. Putting an entry in
counts as using it, and so does reading it. When a third key comes in, the entry that hasn't
been used for the longest time is forgotten.

It has a bug. Don't look for it in the code. Make the computer find it.

1. Write `simpleCache`, which does the same with a list of keys and values.
2. Write `answers cache ops`. It starts with an empty cache, runs the operations in order,
   and gives what each `Get` returned.
3. Write `agrees cache ops`: does this cache give the same answers as `simpleCache`?
4. Find the bug:

   ```
   $ ./check --ghci 05/08
   ghci> quickCheck (agrees clockedCache)
   ```

   Copy the shrunk list of operations into `culprit`. The shortest one has 5. QuickCheck can
   stop at a longer one, because it only takes operations away and never swaps two. If it
   does, run it again.

The five steps tell you what's wrong. Then look at the code, and see how innocent the bug
looks.

## The interface

```haskell
simpleCache :: Cache [(Key, Value)]
answers     :: Cache c -> [Op] -> [Maybe Value]
agrees      :: Cache c -> [Op] -> Bool
culprit     :: [Op]
```

`empty cache`, `put cache key value state` and `get cache key state` use a cache. The state
is an ordinary value that you pass from one step to the next.

## A note on `<$>` and `<*>`

The starter's `Arbitrary` instance has a line you haven't seen before:

```haskell
Put <$> key <*> elements "abc"
```

It makes a random key and a random letter, and gives both to `Put`. Read `<$>` as "apply to
the first random value" and `<*>` as "and to the next one". Aspect 06 shows that they work
on much more than random values.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex08BreakTheCache.hs`.
