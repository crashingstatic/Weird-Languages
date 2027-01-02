# Exercise 02: First Rule

## What you're learning

A **rule** makes new things true out of old ones:

```prolog
uncle(Uncle, Child) :- brother(Uncle, Parent), parent(Parent, Child).
```

Read `:-` as "if", and `,` as "and". For your Clojure engine, the same rule would be
`[(uncle ?u ?c) [?u :brother ?p] [?p :parent ?c]]`.

`Parent` appears twice. **The same name in one rule is always the same thing.** That's the only
link between the two conditions. The name means nothing outside its rule.

## The problem

The school also knows who takes which course, which book each course uses, and who wrote which
book. Write three rules:

- `teaches_student(Teacher, Student)`: Teacher has Student in a class.
- `needs(Student, Book)`: Student has to buy Book.
- `own_book(Teacher)`: Teacher uses a book in class that they wrote themselves.

## The interface

```prolog
teaches_student(Teacher, Student)
needs(Student, Book)
own_book(Teacher)
```

In the starter, `takes/2` says which student takes which course, `book/2` says which book a course
uses, and `wrote/2` says who wrote a book.

## Hints

- Say the rule as an English sentence with "if" and "and" first. Then look for the things that are
  mentioned twice.
- An answer can appear twice when it's true for two reasons. That's fine. Your Clojure engine gave
  you a set, and Prolog gives you one answer after the other.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/02`.
