# Exercise 09: Nobody Checks Names

## What you're learning

Ask who booked the *libary*, and Prolog says `false`. It's not an error. Nobody booked a room
called `libary`, so the answer is correct.

In the Haskell module you'd have written the rooms down as a type:

```haskell
data Room = Library | Lab
```

Then GHC would have rejected every misspelled room in the program. **Prolog has no such list, and
no compiler that would check it.** That's a real weakness. But data is easy to ask questions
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

- Look at the answer above. What kind of thing is Fact?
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

**One question to think about:** GHC checks the names in your *program*. Your crash finder from the
Haskell capstone read programs from files. Who noticed when one of those used a variable that had
no value?
