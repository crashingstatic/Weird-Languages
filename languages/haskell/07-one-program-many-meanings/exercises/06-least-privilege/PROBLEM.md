# Exercise 06: Least Privilege

## What you're learning

You let other people write plugins for your program. They should be able to read a setting
and say something to the user. What stops one from reading `/etc/passwd`?

Usually, nothing in the code. You need a separate process, or a container, or a careful
review of every version. The language can't help, because any function can do anything.

In Haskell, a function's type says what it can do. Until now you've used that to *describe*
code. Here you'll use it as a security boundary.

## The problem

The class `Allowed` lists the two things a plugin may do. The type of a plugin is this:

```haskell
type Plugin a = IO a
```

That's far too much.

1. Change `Plugin`, so that a plugin can use the two functions of `Allowed` and nothing
   else. A plugin that tries to open a file must not **compile**.
2. Write `greeter`, a plugin.
3. Write `runPlugin`, which runs a plugin without any I/O. You'll need a type of your own
   that is `Allowed`, like `Fake` in exercise 05.

You can't write `runPlugin` before you've changed `Plugin`. With `IO` there'd be no way to
do it, and that's a good sign.

## The interface

```haskell
class Monad m => Allowed m where
  setting :: String -> m (Maybe String)
  say     :: String -> m ()

type Plugin a   -- for you to change

greeter   :: Plugin ()
runPlugin :: Plugin a -> [(String, String)] -> (a, [String])
```

## Hints

- `checkSession` in exercise 05 couldn't open a file either. Look at its type. It worked for
  *any* `m` with the right abilities.
- To say "for any `m`" inside another type, write it out: `forall m. ... => m a`.
- In `runPlugin`, you choose the `m`. Using the plugin where your own type is expected is
  enough: `case plugin of Sandbox action -> ...`.

## How far can you trust it?

Haskell has a way out, `unsafePerformIO`, which hides I/O inside a pure value. GHC can
refuse modules that import it. Read about "Safe Haskell" in the GHC User's Guide before you
rely on this with real untrusted code. And no type stops a plugin from looping forever or
using up memory.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex06LeastPrivilege.hs`.
