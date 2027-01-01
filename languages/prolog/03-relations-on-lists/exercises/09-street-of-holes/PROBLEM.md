# Exercise 09: A Street of Holes

## What you're learning

You've solved a puzzle like this. In Haskell's 06/06, `arrangements` made every building, and
`guard` dropped the wrong ones. That was fine for 120 of them. For the long street below, there are
24,883,200,000.

There's another way to look at it: **a clue isn't a test. It's a piece of the answer.** "The
English live in the red house" doesn't check a finished street. It tells you something about a
street that you don't know yet. What does the street look like before you've read the first clue?

## The problem

**First, a short street.** There are three houses in a row, in the colors red, green and blue. In
each lives someone else, with a different pet.

1. The English live in the red house.
2. The jaguar belongs to the Spanish.
3. The Japanese live right after the snail's owner (one house to the right).
4. The snail's owner lives right before the blue house.
5. The Spanish live in the first house.
6. Someone has a zebra.

Write `short_street(Houses)`, with `Houses` a list of three `house(Color, Person, Pet)`.

**Then the long one.** Five houses, all different, as
`home(Color, Person, Pet, Drink, Instrument)`:

1. The English live in the red house.
2. The Spanish have a dog.
3. They drink coffee in the green house.
4. The Ukrainians drink tea.
5. The green house is right after the ivory one.
6. The violin player keeps snails.
7. The piano is in the yellow house.
8. They drink milk in the middle house.
9. The Norwegians live in the first house.
10. The drummer lives next to the fox.
11. The piano is next to the house with the horse.
12. The flute player drinks juice.
13. The Japanese play the harp.
14. The Norwegians live next to the blue house.

Someone drinks water, and someone has a zebra. Write `long_street(Houses)`. Use atoms like
`english`, `spanish`, `ukrainian`, `norwegian`, `japanese`, `dog`, `snails`, `fox`, `horse`,
`zebra`, `drums`.

## The interface

```prolog
short_street(-Houses)
long_street(-Houses)
```

## Run the tests

From `languages/prolog/`:

```bash
./check 03/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/09`.

## After it passes

Your program is the list of clues, in the order in which they were given. Look for the part that
solves the puzzle. There isn't one.

[.solutions/old-way.pl](.solutions/old-way.pl) builds a complete street, and then checks the
clues. It solves the short one, where there are 216 streets. For the long one it needs hours, and
yours needs a fraction of a second.
