# Exercise 02: One Clause per Case

## What you're learning

An Erlang function has clauses, like a predicate in Prolog, and guards, like a function in Haskell.
It looks familiar. That's the danger.

## Notation

```erlang
shipping(0) -> nothing;
shipping(Kg) when Kg > 30, Kg rem 10 =:= 0 -> pallets;
shipping(_) -> parcel.
```

- A call uses the first clause that fits, from top to bottom. The others aren't looked at, whatever
  happens next.
- What follows `when` is a **guard**. A comma in it means that both must be true.
- `rem` is the remainder. `=:=` means "is equal to", and `=/=` the opposite.
- `;` ends each clause but the last, which ends with a dot.

If no clause fits, the program stops.

## The problem

A newspaper prints the prices of a museum like this:

> A ticket is 12. From the age of 65, it's 8. On Mondays, everyone pays 5. Children under 6 are
> always free.

A colleague has worked with Prolog for years, and made a clause out of each sentence:

```erlang
price(_, _) -> 12;
price(_, Age) -> Age >= 65, 8;
price(monday, _) -> 5;
price(_, Age) -> Age < 6, 0.
```

Erlang accepts it, with a few warnings. But everyone pays 12. Repair it. Four clauses are still
enough, and you don't need `if`.

## The interface

```erlang
price(Day, Age)  % price(monday, 30) is 5
```

Days are atoms, and a free ticket costs 0.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/02`.
