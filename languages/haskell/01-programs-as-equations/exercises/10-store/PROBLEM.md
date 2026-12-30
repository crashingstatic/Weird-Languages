# Exercise 10: A Store

## What you're learning

This is the first piece of the capstone. A program needs somewhere to keep its variables,
so you'll write a store of named values. You'll also see what "assignment" means when
nothing can be changed.

## The problem

A `Store v` holds values of type `v` under names.

- `readVar name store` is the value of that variable, if it has one.
- `writeVar name value store` is a store where that variable has the new value and every
  other variable is as it was.

`writeVar` doesn't change anything. It gives you a new store, and the old one still has
its old values.

Writing to a name that already exists replaces its value. **A store never has two entries
for one name.** Without that rule, a loop that counts to a million would leave a million
old counters behind.

## The interface

The two types are in the starter. Keep them as they are, because later aspects import
this module.

```haskell
type Name = String
type Store v = [(Name, v)]

readVar  :: Name -> Store v -> Maybe v
writeVar :: Name -> v -> Store v -> Store v
```

## Where this goes

`v` could be anything, and you've seen what that means: neither function can look at the
values. So the same code will hold numbers in aspect 02 and formulas such as `a + 1` in
the capstone. You won't have to change a line.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex10Store.hs`.
