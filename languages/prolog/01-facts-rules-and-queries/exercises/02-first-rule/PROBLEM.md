# Exercise 02: First Rule

## What you're learning

A **rule** makes new things true out of old ones:

```prolog
uncle(Uncle, Child) :- brother(Uncle, Parent), parent(Parent, Child).
```

Read `:-` as "if", and `,` as "and". Uncle is an uncle of Child **if** Uncle is a brother of
some Parent, **and** that Parent is a parent of Child.

`Parent` appears twice. **The same name in one rule is always the same thing.** That's the only
link between the two conditions, and it does what a join does in SQL. The name means nothing
outside its rule.

## The problem

The school also knows who takes which course, and which book each course uses. Finish two rules:

- `teaches_student(Teacher, Student)`: there's a course that Teacher teaches and Student takes.
- `needs(Student, Book)`: Student takes a course that uses Book.

## The interface

```prolog
teaches_student(Teacher, Student)
needs(Student, Book)
```

In the starter, `takes/2` says which student takes which course, and `book/2` says which book a
course uses.

## Hints

- Say the rule as an English sentence with "if" and "and" first. Then look for the thing that's
  mentioned twice.
- An answer can appear twice when it's true for two reasons. That's fine.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/02`.
