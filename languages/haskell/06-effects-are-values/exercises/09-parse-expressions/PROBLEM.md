# Exercise 09: Parse Expressions

## What you're learning

A grammar for arithmetic has one rule for each level of precedence. With parsers as values,
each rule is a line of code.

You've solved precedence and grouping before, in the `infix` macro (exercise 07/05 of the
Clojure module). There, the whole list was in front of you, and you could look for the
operator that's applied last. A parser reads from left to right, and doesn't know what's
coming.

- **Precedence** is easy this way. If a sum is made of *terms*, and a term is made of
  *atoms*, then the `*` in `a + b * 2` comes first by itself.
- **Grouping** is harder. `a - b - 1` means `(a - b) - 1`. The rule "a sum is a sum, a minus,
  and a term" says so, but a parser that begins by calling itself never reads anything.

## The problem

Write a parser for this grammar:

```
expression  =  term, then any number of  ("+" or "-") term      grouped from the left
term        =  atom, then any number of  "*" atom               grouped from the left
atom        =  number
            |  name
            |  "(" "-" number ")"
            |  "(" expression ")"
condition   =  expression ("<" or "<=" or "==" or "!=") expression
```

Start with `chainLeft item operator`. It reads an item, then any number of operators and
items, and groups them from the left. The operator is a parser that gives a *function*:

```haskell
chainLeft number ((-) <$ symbol "-")    -- reads "10 - 3 - 2" as 5
```

`x <$ p` runs `p` and gives `x` instead of what `p` read.

`expression` stops where the expression ends, and leaves the rest of the text for the next
parser. It doesn't have to check that nothing is left.

Two of the tests use the best test a parser can have. They render random expressions with
your `render` from 04/08, read the text, and compare. That checks precedence, grouping and
parentheses in both exercises at once.

## The interface

```haskell
chainLeft  :: Parser a -> Parser (a -> a -> a) -> Parser a
expression :: Parser Expr
condition  :: Parser Cond
```

## Run the tests

From `languages/haskell/`:

```bash
./check 06/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex09ParseExpressions.hs`.
