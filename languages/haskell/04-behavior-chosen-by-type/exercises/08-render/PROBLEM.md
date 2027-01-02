# Exercise 08: Render

## What you're learning

`show` prints a program as constructors, and nobody wants to read that. You'll write a
second way to turn values into text, as a class of your own with six instances.

The interesting part is parentheses. In Clojure's 05/07, `stringify` printed them
everywhere, and that was easy. Printing only the ones that are needed means knowing how each
expression will be read.

## The problem

Write a `Render` instance for each type in your language.

**Expressions.** Put one space on each side of an operator. Negative numbers always get
parentheses, as in `x - (-3)`. Everything else gets them only when the text would otherwise
mean something different:

- `*` comes before `+` and `-`, so `x + y * z` needs none and `x * (y + z)` does.
- Operators of the same level are read from left to right. So `x - y - z` means
  `(x - y) - z`, and `x - (y - z)` needs parentheses.
- Do the same for `x + (y + z)`. The sum is the same either way, but the tree isn't. In
  aspect 06 you'll turn text back into a program, and it should come back exactly as it was.

**Conditions** look like `x < 1`, with `<`, `<=`, `==` or `!=`.

**Statements and programs** look like C. Blocks are indented by two more spaces:

```
input len, off;
if (len < 64) {
  if (off < 64) {
    end = off + len;
    assert(end <= 64);
  }
}
```

An `if` with something in its second block goes on with `} else {`. If the second block is
empty, there's no `else`:

```
if (x == y) {
  x = 1;
} else {
  y = 2;
}
```

A `while` looks like an `if` without an `else`. A program without inputs has no `input`
line. Separate the lines with `"\n"`, and don't add one at the end.

## The interface

```haskell
class Render a where
  render :: a -> String

-- instances for ArithOp, RelOp, Expr, Cond, Stmt and Program
```

`intercalate ", " ["a", "b"]` is `"a, b"`.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex08Render.hs`.
