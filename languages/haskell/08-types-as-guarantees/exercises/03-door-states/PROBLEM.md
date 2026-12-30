# Exercise 03: Door States

## What you're learning

Many things have to happen in the right order. Open a file, then read it. Check the
signature, then parse. Log in, then transfer the money. Usually the object keeps its state
in a field, each method checks it, and somebody forgets one of the checks.

If the state is in the *type*, then each function says which state it needs and which one it
gives back:

```haskell
open :: Door Closed -> Door Open
```

There's nothing to check and nothing to forget. Opening an open door doesn't compile.

In the last two exercises, the states were empty types, and nothing stopped you from writing
`Text Int`. The extension `DataKinds` fixes that. It lets you use the constructors of an
ordinary `data` type inside types:

```haskell
data DoorState = Open | Closed | Locked
data Door (state :: DoorState) = Door Int [String]
```

Now `state` can only be `Open`, `Closed` or `Locked`.

## The problem

Fix the five loose types, and fill in the blanks:

- A new door is closed, and nothing has happened to it yet.
- A closed door can be opened or locked. An open door can be closed.
- A locked door can only be unlocked. With the right code, that gives a closed door and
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

After `let opened = open door`, the old `door` still exists, and its type still says that
it's closed. For a value that's never changed, that's fine. For a real door or a real
socket, it's a hole. Rust closes it, because there `open` can use up its argument.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex03DoorStates.hs`.
