# Exercise 03: Skip the Comments

## What you're learning

Erlang has no loops, and you haven't needed one for three modules. But so far, a recursive function
has mostly called itself. Here there are two, and they call each other.

## Notation

As in Prolog, `[First | Rest]` is a list. And text is a list of character codes, so `"hi"` is
`[104, 105]`.

```erlang
"GET " ++ Path = "GET /index.html"   % Path is "/index.html"
```

In a pattern, what's on the left of `++` must be known text.

## The problem

Take the comments out of a C program. A comment begins with `/*`, and ends at the first `*/`.

```erlang
strip("a /* b */ c")   % "a  c"
```

Everything outside of comments stays as it is.

The starter has both functions, with blanks. While they run, the program must know whether it's
inside a comment. Where does it keep that?

## The interface

```erlang
strip(Text)   % the text, without its comments
```

## Run the tests

From `languages/erlang/`:

```bash
./check 01/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/03`.
