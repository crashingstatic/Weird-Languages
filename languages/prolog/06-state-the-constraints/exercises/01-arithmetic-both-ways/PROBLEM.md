# Exercise 01: Arithmetic Both Ways

## What you're learning

In 03/05 you met the one-way street of arithmetic. `N is N0 + 1` has to know N0.

The library `clpfd` has another kind of arithmetic, for whole numbers. **`N #= N0 + 1` doesn't
calculate. It states a fact about two numbers**, and it holds even if you know neither of them.

```
?- 7 #= X + 2.
X = 5.

?- X #> 3, X #< 6.
X in 4..5.
```

The second answer is new. X isn't a number yet, but it's not just a hole either. Prolog knows what
it can still be. The other comparisons are `#\=`, `#<`, `#>=` and `#=<`.

(CLP(FD) stands for "constraint logic programming over finite domains".)

## The problem

Fill in three predicates:

- `size(List, N)`: List has N items. Now the question "which lists have 3 items?" works, and the
  search ends.
- `total(Numbers, Sum)`: this also finds a number that's missing from the list.
- `celsius(C, F)`: C degrees Celsius are F degrees Fahrenheit. The formula is F = C × 9/5 + 32.
  Whole numbers only, so get rid of the division first.

## The interface

```prolog
size(?List, ?N)
total(?Numbers, ?Sum)       % the length of the list must be known
celsius(?C, ?F)
```

## Hints

- For `size` to end when only N is known, N must run out. Say that a list with a first item has
  more than 0 items, *before* you go on to the rest.
- Multiply both sides of the formula by 5.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/01`.
