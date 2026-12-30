# Exercise 03: A New Constructor

## What you're learning

Programs change. When a type gets a new case, which code has to change with it? In most
languages you search the project and hope. Here you ask the compiler.

## The problem

`Event` describes the lines of a security log. Someone has just added `PasswordReset`, and
none of the four functions below it know about that yet.

Run the test and read the **warnings** at the top, before the test results. Each names a
function and the case it's missing:

```
src/A02/Ex03NewConstructor.hs:16:1: warning: [GHC-62161] [-Wincomplete-patterns]
    Pattern match(es) are non-exhaustive
    In an equation for `describe':
        Patterns of type `Event' not matched: PasswordReset _
```

Work through them until every test passes:

- `describe` gives `"ana reset a password"`.
- `actor` gives the user.
- `bytesMoved` is 0, because a reset moves no data.
- `needsReview` is `True`. Password resets always need a person to look at them.

**There are four functions and only three warnings.** Work out why before you fix the
fourth. Then change that function so that the next new event will get a warning there too.

## The interface

```haskell
describe    :: Event -> String
actor       :: Event -> User
bytesMoved  :: Event -> Int
needsReview :: Event -> Bool
```

## Hints

- `++` joins two strings.
- A `_` pattern matches everything, including cases that don't exist yet. That's
  sometimes what you want. In a security check, it rarely is.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex03NewConstructor.hs`.
