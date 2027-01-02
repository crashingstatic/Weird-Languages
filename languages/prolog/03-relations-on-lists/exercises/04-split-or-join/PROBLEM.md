# Exercise 04: Split or Join

## What you're learning

Every standard library has a pair of functions for this:

```java
String[] parts = path.split("/");
String path    = String.join("/", parts);
```

They're written apart, so they can disagree. In Haskell you'd state a law,
`join (split path) == path`, and look for a counterexample. But both are about one relation:
**this list, with these separators, has these parts.** Say that once.

## The problem

Write `fields(Parts, Separator, List)`. Between any two parts there's a separator, and no part
contains one:

```
?- fields(Parts, /, [usr, local, /, bin]).
Parts = [[usr, local], [bin]].

?- fields([[usr, local], [bin]], /, List).
List = [usr, local, /, bin].
```

A part can be empty: `[a, /, /, b]` has the parts `[a]`, `[]` and `[b]`. The empty list has one
part, which is empty.

There must be exactly one answer in each direction, and then the search must end.

## The interface

```prolog
fields(?Parts, +Separator, ?List)   % Parts or List must be known
```

## Hints

- `joined` can split the list at a separator, but it finds *every* one. How do you get only the
  first?
- Nobody may know the items of a part yet. What can you still say about them?

## Run the tests

From `languages/prolog/`:

```bash
./check 03/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/04`.

## After it passes

Both directions agree because there's only one description to agree with. So there's no law to
test.

[.solutions/old-way.pl](.solutions/old-way.pl) is a good splitter. It walks through the list,
collects items in a second list, and starts a new part at each separator. You could call it from
Java and nobody would complain. But it asks each item "are you the separator?", and when the list
is what you're looking for, there's nobody to ask.
