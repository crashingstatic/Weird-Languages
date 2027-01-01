# Exercise 03: First and Rest

## What you're learning

Erlang has no loops. To go through a list, a function takes something off its front, and calls
itself for the rest. So the question is always the same: **what does the next call still have to
know?**

## Notation

```erlang
[First | Rest] = [a, b, c]      % First is a, and Rest is [b, c]
[A, B | Rest] = [a, b, c]       % A is a, B is b, and Rest is [c]
```

- `[]` is the empty list. `[First | Rest]` doesn't fit it, because it has no first element.
- On the right of `=`, or as a result, `[x | List]` is a new list with `x` in front.

## The problem

A sensor reports its state every second, and most reports say the same as the one before. Squeeze
them: of equal neighbors, only one stays.

```erlang
squeeze([on, on, on, off, on])   % [on, off, on]
```

The last clause is given. The other two are blank.

## The interface

```erlang
squeeze(List)   % the list, without repeated neighbors
```

## Run the tests

From `languages/erlang/`:

```bash
./check 01/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/03`.
