# Exercise 03: Door States

## What you're learning

Many things have to happen in the right order. Open a file, then read it. Check the
signature, then parse. Log in, then transfer the money. In exercise 07/09 of the Clojure
module, your state machine looked up each event and ignored the ones that didn't fit. So the
mistake was still possible, and it was silent.

If the state is in the *type*, then each function says which state it needs and which one it
gives back:

```haskell
send :: Mail Signed -> Mail Sent
```

There's nothing to check and nothing to forget. Sending a mail that isn't signed doesn't
compile.

In the last two exercises, the states were empty types, and nothing stopped you from writing
`Text Int`. The extension `DataKinds` fixes that. It lets you use the constructors of an
ordinary `data` type inside types:

```haskell
data DoorState = Open | Closed | Locked
data Door (state :: DoorState) = Door Int [String]
```

Now `state` can only be `Open`, `Closed` or `Locked`.

## The problem

Fix the five loose types, so that GHC accepts the first two lines and rejects the rest:

```haskell
lock (close (open (newDoor 1)))
fmap open (unlock 1 (lock (newDoor 1)))

close (newDoor 1)
close (close (open (newDoor 1)))
open (open (newDoor 1))
open (lock (newDoor 1))
lock (open (newDoor 1))
unlock 1 (newDoor 1)
fmap close (unlock 1 (lock (newDoor 1)))
```

Then fill in the blanks. Nothing has happened to a new door yet. `unlock` with the right code
notes `"unlocked"`. With the wrong code, it gives `Nothing`.

## The interface

```haskell
newDoor :: Int -> Door ...
open    :: Door ... -> Door ...
close   :: Door ... -> Door ...
lock    :: Door ... -> Door ...
unlock  :: Int -> Door ... -> Maybe (Door ...)
```

## Hints

- Draw the states and the arrows between them first. Each function is one arrow.
- `unlock` has an answer that isn't known until run time. Its type makes the caller look at
  the `Maybe` before they have a door they can open.

## What it doesn't do

After `let opened = open door`, the old `door` still exists, and you can open it again. For a
value that's never changed, that's fine. For a real door or a real socket, it's a hole. Rust
closes it, because there `open` can use up its argument.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex03DoorStates.hs`.
