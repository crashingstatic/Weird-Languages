# Exercise 04: Impossible States

## What you're learning

This is the main idea of the aspect: **choose a type that can't hold a value that makes no
sense.** Then you don't check for those values, test for them or document them. Nobody can
create one.

## The problem

Here is how a network connection often looks in C:

```c
struct connection {
    bool  connected;
    int   tries;        // only matters while connecting
    char *session_id;   // NULL unless connected
    char *error;        // NULL unless it failed
};
```

The comments are rules that every function has to follow. What does it mean if `connected`
is false and `session_id` is set? Perhaps someone forgot to clear it, and the next
function that only checks `session_id` will use a dead session. The struct allows that, so
sooner or later someone will write it.

Only four situations make sense:

| State | What you know in that state |
|-------|-----------------------------|
| `Connecting` | which try this is, starting from 1 |
| `Open` | the session ID |
| `Failed` | the reason |
| `Closed` | nothing |

First, change `data Connection` so that each constructor carries what its row says. Use
`Int` for the try, and `String` for the session ID and the reason. Then write the five
functions:

- `start` is a new connection, on try 1.
- `accepted sessionId` opens a connection that is connecting.
- `timedOut` moves a connecting one to its next try. When the third try times out, it's
  `Failed "no answer after 3 tries"`.
- `close` closes a connection in any state.
- `session` is the session ID, if there's a live session.

`accepted` and `timedOut` leave every other state as it is, because such an event can
arrive late.

The last three tests ask GHC to compile a few lines. One of them builds a closed
connection with a live session, and passes only if GHC **rejects** it.

## The interface

```haskell
start    :: Connection
accepted :: String -> Connection -> Connection
timedOut :: Connection -> Connection
close    :: Connection -> Connection
session  :: Connection -> Maybe String
```

## Hints

- Change the type first. Until you do, no test can run, because `Open "s-42"` isn't valid
  yet. GHC's errors point at the lines of the test that need your change.
- `accepted _ other = other` is a good last equation. You really do mean "every other
  state" here.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/04
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex04ConnectionStates.hs`.
