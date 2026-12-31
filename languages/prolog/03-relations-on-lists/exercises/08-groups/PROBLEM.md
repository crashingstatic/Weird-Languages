# Exercise 08: Groups

## What you're learning

Now you choose the helpers. The predicate below is easy to write as a loop. The point is to write it so
that it isn't one.

**Ask of each line whether it still makes sense when the *other* argument is the known one.** If a line
only makes sense as "now do this", it has a direction.

## The problem

Write `groups(List, Groups)`: Groups are the runs of equal neighbors in List.

```
?- groups([a, a, b, a], Groups).
Groups = [[a, a], [b], [a]].

?- groups(List, [[a, a], [b], [a]]).
List = [a, a, b, a].
```

Not every list of lists is a list of groups. `[[a], [a]]` isn't, because those two would be one group. A
group with different items isn't one either, and a group can't be empty.

There must be exactly one answer in each direction, and then the search must end.

## The interface

```prolog
groups(?List, ?Groups)   % List or Groups must be known
```

## Run the tests

From `languages/prolog/`:

```bash
./check 03/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/08`.

## After it passes

There are four ways to be wrong here, and the backward direction found them all for you. Asking a program
for its input is a thorough way to test whether it means what you think it means.

[.solutions/old-way.pl](.solutions/old-way.pl) walks along the list, and remembers the current group. It uses
`==` to compare and `->` to decide, and both of them need something that's already there.
