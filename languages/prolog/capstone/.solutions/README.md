# Reference Implementation Notes

This is a complete protocol breaker. Each milestone's version is in its own `.solutions/` folder.
Together they have about 270 lines of code, without comments and blank lines. That's possible
because the aspects did most of the work.

If you haven't finished yet, try a little longer. Most of what you'd find here is something you'd
have come up with yourself. If you have, compare your version with the notes below.

## What each milestone uses

### [Milestone 1](../01-load/.solutions/solution.pl): aspect 05

`meaning` reads one line. The new kinds of lines have a grammar of their own, and all others go to
05/10, one at a time. Which line is wrong is a question about the list of lines, not about the
grammar.

`unknown` says what a mistake looks like, once for each kind. Nothing here decides in which order
to look.

### [Milestone 2](../02-scripts/.solutions/solution.pl): aspects 02 and 03

The whole memory of a player is one list of `Name=Value`. The first clause of `seen` looks a message
up, whether it's a name or a box. That's why a box that can't be opened comes out as the same hole
the second time, without another rule.

The result is a term with holes, and `new_run` copies it. A script in most languages would be
a function, with a state and an instance for each run.

### [Milestone 3](../03-eve/.solutions/solution.pl): aspect 04

`opened` is from 04/10, almost unchanged. New is the question whether Eve could have *composed* a
message, without having it as a whole. `needed` uses it to throw away what's superfluous.

This is the only part in which `==` is everywhere. It asks questions about terms with holes, and
answers aren't allowed to change what they're about.

### [Milestone 4](../04-wait/.solutions/solution.pl): aspect 07

There are 13 clauses that say what Eve can do, and one that says what a goal waits for. They read
like 04/10. The difference is who runs them: not Prolog, but your own `solve_waiting`.

There's a trap in it that isn't your fault. SWI-Prolog can check that a term doesn't become a part
of itself, but `clause` ignores that setting. So the comparison is in the body, with `=`.

### [Milestone 5](../05-attack/.solutions/solution.pl): aspects 03, 04 and 08

`go` has three cases: someone can send, enough has been accepted, or someone accepts the next
message. The `->` after the first two is safe, because nothing is lost by sending early.

`Accepted` is a list with a known length and unknown items. `shortest` provides it, and `go` takes
one item off for each message. So there's no counter, and no search order in `go`.

### [Milestone 6](../06-trust/.solutions/solution.pl): aspects 02 and 04

`\+` around "there's another player who agrees". With holes, `\+` is only right if nothing gets
filled in inside, and `==` takes care of that. This is the whole of aspect 04's warning, in one
clause.

### [Milestone 7](../07-time/.solutions/solution.pl): aspect 06

The search doesn't know that times exist. Milestone 2 puts a hole where a time will be, milestone
4 makes two of them the same when Eve passes on a message, and here they get their constraints.
There's no code that finds out where a timestamp came from.

### [Milestone 8](../08-explain/.solutions/solution.pl): aspects 07 and 08

The rules of milestone 4 are used a third way. `solve_waiting` ran them with goals that wait, and
now `why` runs them to get a proof. Neither knows anything about messages.

`slowly` puts a run in front that has only one step: it gets the secret. If it finishes, then
Eve had the secret. For a value that Bob was sent, that step comes at the end of his own run,
which also makes sure that he's done.

## Known limits

- **A hole in the place of a key may turn out to be a public key.** See milestone 8 in the
  [capstone's README](../README.md). `real` rejects such a play, but it's still found first. You
  could remember which keys Eve has used, and add a `dif` for each.
- One run of Alice, one of Bob, and Eve can only be the person that Alice calls. An attack in which
  Bob calls someone too isn't found.
- A box that a player can't open could be compared with one that it has made itself. Here, it
  accepts anything. So there may be an attack that only works on a careless program.
- `recent` only measures a value that some player has made. If Eve made it up herself, look at
  `secret`.
