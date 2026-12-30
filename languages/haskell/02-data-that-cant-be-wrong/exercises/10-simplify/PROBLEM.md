# Exercise 10: Simplify

## What you're learning

Rewriting is where pattern matching is at its best. A rule such as "`x + 0` is `x`" is one
equation. In the capstone, this function keeps formulas readable and stops them from
growing without limit.

## The problem

`simplify` makes an expression smaller without changing its meaning. Apply these rules
wherever they fit, however deep inside:

| Expression | Becomes |
|------------|---------|
| two numbers with any operator | the result |
| `x + 0`, `0 + x`, `x - 0` | `x` |
| `x * 1`, `1 * x` | `x` |
| `x * 0`, `0 * x` | `0` |

Here `x` is any expression, not only a variable.

One rewrite can make room for another. `(3 - 2) * x` becomes `1 * x`, and then `x`. The
result shouldn't have any rule left to apply.

You may add rules of your own, as long as the meaning stays the same. One of the tests
compares the value before and after for thousands of small expressions, so think about each
rule before you add it.

There is one small catch in the table. If `x` has no value in the store, then `x * 0` is a
fault, and `0` isn't. We accept that. The promise is about stores that hold every variable
in the expression.

## The interface

```haskell
simplify :: Expr -> Expr
```

## Run the tests

From `languages/haskell/`:

```bash
./check 02/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex10Simplify.hs`.
