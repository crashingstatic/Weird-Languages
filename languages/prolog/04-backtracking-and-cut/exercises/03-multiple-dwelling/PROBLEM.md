# Exercise 03: Multiple Dwelling

## What you're learning

You've solved this puzzle in exercise 06/06 of the Haskell module. There, a list stood for all
possible worlds, and `guard` dropped the wrong ones:

```haskell
home <- arrangements
guard (miller home > cooper home)
```

Then the rule has done its work, and it's gone. Nobody can ask that program *what was wrong* with a
home, or whether it needs every rule. A guard is code. You can only run it.

**Here a rule can be something that you ask about.** So this time, write down what's wrong.

(SICP builds a search engine for this puzzle, in section 4.3. You've been using one since the first
exercise.)

## The problem

From SICP 4.3.2, with numbers:

> Baker, Cooper, Fletcher, Miller and Smith live on different floors of an apartment house with
> only five floors.
>
> 1. Baker doesn't live on the top floor.
> 2. Cooper doesn't live on the bottom floor.
> 3. Fletcher doesn't live on either the top or the bottom floor.
> 4. Miller lives on a higher floor than Cooper.
> 5. Smith doesn't live on a floor next to Fletcher's.
> 6. Fletcher doesn't live on a floor next to Cooper's.
>
> Where does everyone live?

A home is `home(Baker, Cooper, Fletcher, Miller, Smith)`, with the floor that each lives on, from 1
to 5. Write:

- `breaks(Home, Rule)`: Home breaks the rule with this number.
- `dwelling(Baker, Cooper, Fletcher, Miller, Smith)`: nothing is wrong with these floors.
- `only_breaks(Home, Rule)`: Home would be fine if it weren't for Rule.

Then find out whether the puzzle has a rule that it doesn't need.

**A question to think about:** how would you find that out in the Haskell version?

## The interface

```prolog
breaks(+Home, ?Rule)
dwelling(?Baker, ?Cooper, ?Fletcher, ?Miller, ?Smith)
only_breaks(?Home, ?Rule)
```

## Hints

- `abs(X)` is X without its sign.
- `\+ (A, B)` succeeds if A and B have no answer together.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/03`.
