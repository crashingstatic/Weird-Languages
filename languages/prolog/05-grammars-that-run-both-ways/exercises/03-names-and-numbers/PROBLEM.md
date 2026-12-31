# Exercise 03: Names and Numbers

## What you're learning

The items don't have to be words. For real text they're characters, and Prolog writes a character
as its code, which is a number. **Text in backquotes is a list of codes**, and `0'a` is the code
of the letter a. In a grammar, a string stands for its codes:

```prolog
greeting --> "hello ", name(Name).

?- phrase(greeting, `hello ann`).
```

Sometimes a rule needs a condition that isn't about the text. Put it in braces. **What's in `{ }`
is ordinary Prolog**, and it doesn't read anything:

```prolog
digit(D) --> [Code], { between(0'0, 0'9, Code), D is Code - 0'0 }.
```

## The problem

Fill in the grammar for settings, like `width=120`. The meaning is `width = 120`: an atom, `=`,
and a real number.

- A number is one or more digits.
- A name is one or more small letters. `atom_codes(Atom, Codes)` turns a list of codes into an
  atom.

The `portray_text` line at the top of the starter makes Prolog print a list of codes as text, so
that you can read the answers.

## The interface

```prolog
number(-N)          % grammar rules, for reading
name(-Name)
setting(-Setting)
```

## Hints

- `value(Digits, 0, N)` in the starter works out the number. It's an accumulator, as in 03/05.
- `letter` is `digit` without the calculation.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/03`.
