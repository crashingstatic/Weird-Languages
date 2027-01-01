# Exercise 09: Nobody Checks Names

## What you're learning

Ask who booked the *libary*, and Prolog says `false`. It's not an error. Nobody booked a room
called `libary`, so the answer is correct.

In Haskell you'd write the rooms down as a type:

```haskell
data Room = Library | Lab | Attic
```

After that, a misspelled room doesn't compile, anywhere in the program. **Prolog has no such list,
and no compiler that would check it.** That's a real weakness. But data is easy to ask questions
about, and "which of my facts make no sense?" is a question too.

## The problem

The starter has people, rooms, bookings and keys. Some of the bookings and keys mention people or
rooms that don't exist.

Write `problem(Fact)`, which finds every such fact, and gives the whole fact as its answer:

```
?- problem(Fact).
Fact = booking(ann, libary, tuesday) ;
...
```

You need one new thing. `\+ Goal` succeeds when `Goal` has no answer: `\+ room(attic)` is true if
there's no room called `attic`.

## The interface

```prolog
problem(-Fact)   % Fact is a booking(Person, Room, Day) or a key(Person, Room)
```

## Hints

- A fact can sit inside another one: `problem(key(P, R)) :- key(P, R), ...`
- When you ask `\+ room(R)`, `R` should already be known. Aspect 04 shows what goes wrong
  otherwise.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/09`.

## After it passes

These checks replace a small part of what a type checker does, and you have to remember to write
them and to run them. On the other hand, the same style finds mistakes that types usually don't,
such as a booking for a room that the person has no key to. That would be one more rule.

[.solutions/old-way.pl](.solutions/old-way.pl) is what you get by reading the data and noting the
typos. It's right until the next typo.

**One question to think about:** Haskell checks the names in your *program*. What would it do
about a typo in a file that the program reads?
