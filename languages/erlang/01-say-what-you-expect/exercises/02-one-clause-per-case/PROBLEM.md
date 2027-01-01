# Exercise 02: One Clause per Case

## What you're learning

An Erlang function can have several **clauses**. Each one says which calls it's for, so a function
often needs no `if`.

## Notation

```erlang
shipping(0) -> nothing;
shipping(Kg) when Kg > 30, Kg rem 10 =:= 0 -> pallets;
shipping(_) -> parcel.
```

- A call uses the first clause that fits, from top to bottom. The others aren't looked at.
- What follows `when` is a **guard**. It's only for simple tests. A comma means that both must be
  true.
- `rem` is the remainder, like `%` in C. `=:=` means "is equal to", and `=/=` the opposite.
- `;` ends each clause but the last, which ends with a dot.

If no clause fits, the program stops.

## The problem

**Leap years.** Every fourth year is a leap year, such as 2024. But 1900 wasn't one, because the
first year of a century is an exception. And 2000 was one, because every 400 years, there's an
exception to the exception. The starter has three clauses with blanks. They're enough.

**The museum.** The newspaper prints its prices like this:

> A ticket is 12. From the age of 65, it's 8. On Mondays, everyone pays 5. Children under 6 are
> always free.

Write one clause for each of the four sentences.

## The interface

```erlang
leap(Year)       % true or false
price(Day, Age)  % price(monday, 30) is 5
```

Days are atoms, and a free ticket costs 0.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/02`.
