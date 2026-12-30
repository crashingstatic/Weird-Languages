# Exercise 06: Multiple Dwelling

## What you're learning

You wrote "and then" for lists: go on with every item, and join the results. With `do`, that
turns into something surprising:

```haskell
do x <- [1, 2, 3]
   y <- "ab"
   pure (x, y)
```

gives all six pairs. Read `x <- [1, 2, 3]` as "x is one of these". A list stands for all the
possible answers, and `do` tries every combination.

`guard condition` gives up on a possibility. For a list, `guard False` is `[]`: nothing to go
on with.

If this looks familiar, it is. A list comprehension is another way to write `do` for lists.

SICP adds this to its language in section 4.3, by rewriting the interpreter so that it can go
back and try again. Here it's a library, and you've already written it.

## The problem

SICP's puzzle from section 4.3.2:

> Baker, Cooper, Fletcher, Miller and Smith live on different floors of an apartment house
> with only five floors.
>
> - Baker doesn't live on the top floor.
> - Cooper doesn't live on the bottom floor.
> - Fletcher doesn't live on either the top or the bottom floor.
> - Miller lives on a higher floor than Cooper.
> - Smith doesn't live on a floor next to Fletcher's.
> - Fletcher doesn't live on a floor next to Cooper's.
>
> Where does everyone live?

1. Write `arrangements`: every way to put five people on different floors.
2. Write `dwellings`: the arrangements that follow the rules.

Your solution should read like the puzzle.

## The interface

```haskell
data Building = Building {baker, cooper, fletcher, miller, smith :: Int}

arrangements :: [Building]
dwellings    :: [Building]
```

## Hints

- After `b <- [1 .. 5]`, the next person can be on any floor *except* `b`.
- `baker home` is Baker's floor.
- "Next to" means that the difference is 1. `abs` removes a minus sign.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex06MultipleDwelling.hs`.
