# Exercise 01: First Facts

## What you're learning

A Prolog program is a list of things that are true. There's no `main`, and nothing runs until you
ask a question. Then Prolog looks through the list for answers.

This is a **fact**:

```prolog
teaches(ada, logic).
```

It says that Ada teaches logic. `teaches` is the name of a **predicate**, and it doesn't return
anything. It's true for some pairs of things, and not for others.

Three rules of spelling matter from the first line:

- Names of things start with a small letter: `ada`, `logic`. They're called **atoms**.
- A capital letter or `_` starts a **variable**. Think of it as a hole that an answer can fill.
- Everything ends with a dot.

## The problem

A small school keeps a list of who teaches what. [starter.pl](starter.pl) has some of the facts,
and four blanks, written `___`.

**Run the test before you change anything.** Each test is a question. When the answer is wrong,
you see the question itself:

```
  FAIL  Who teaches logic?
          ?- teaches(Who, logic).
          There's still a blank (___) on line 11.
```

Fill in the blanks, and run it again. Then ask some questions of your own:

```
$ ./ask 01/01
?- teaches(grace, compilers).
true.

?- teaches(grace, What).
What = compilers ;
What = networks.
```

Type `;` to see the next answer. Look at what happened: one list of facts answered two different
questions, and you didn't write any code for either. Now put the hole first, and then use two
holes.

## The interface

```prolog
teaches(Teacher, Course)   % Teacher teaches Course
```

Prolog programmers write `teaches/2`, because it has 2 arguments.

## Hints

- An atom needs no quotes. `alan` is an atom, and `Alan` is a variable.
- `false.` means that nothing in the program makes it true. It doesn't mean that you made a
  mistake.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/01`.
