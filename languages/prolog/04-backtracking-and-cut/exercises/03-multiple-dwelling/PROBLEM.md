# Exercise 03: Multiple Dwelling

## What you're learning

SICP builds a search engine to solve this puzzle. It takes all of section 4.3: a new version of
the interpreter that can go back and try again. You've been using one since the first exercise.

## The problem

From SICP 4.3.2:

> Baker, Cooper, Fletcher, Miller and Smith live on different floors of an apartment house with only five
> floors.
>
> - Baker doesn't live on the top floor.
> - Cooper doesn't live on the bottom floor.
> - Fletcher doesn't live on either the top or the bottom floor.
> - Miller lives on a higher floor than Cooper.
> - Smith doesn't live on a floor next to Fletcher's.
> - Fletcher doesn't live on a floor next to Cooper's.
>
> Where does everyone live?

Fill in the rules, and the last blank in `apart`.

If you did the Haskell module, you've solved this in exercise 06/06. There, a list stands for all
possible worlds, and `guard` drops the wrong ones:

```haskell
home <- arrangements
guard (miller home > cooper home)
```

Read yours next to it. Both say what a solution looks like, and neither has a loop. But the
Haskell program is a function that returns a list. **Yours is a statement about five people**, and
you can fill in any of them.

**A question to think about:** ask `dwelling(B, C, F, M, 5)` in `./ask 04/03`. What would you have
to change in the Haskell version to ask that?

## The interface

```prolog
dwelling(?Baker, ?Cooper, ?Fletcher, ?Miller, ?Smith)    % the floor that each lives on, from 1 to 5
```

## Hints

- `=\=` means that two numbers are different, and `abs(X)` is X without its sign.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/03`.
