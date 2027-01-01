# Exercise 05: Missing or Broken

## What you're learning

"It isn't there" and "I can't tell" are two different things. Many programs use the same answer for
both, such as `null` or -1.

## Notation

`case` chooses like the clauses of a function, but in the middle of one:

```erlang
case weather(paris) of
    {rain, Mm} when Mm > 10 -> umbrella;
    {rain, _} -> run;
    sun -> walk
end
```

Functions that may have no answer usually return `{ok, Value}` if they have one, and an atom if
they don't.

## The problem

A program's settings are a list of pairs, and some settings are optional:

```erlang
find(port, [{port, 8080}, {host, "localhost"}])    % {ok, 8080}
find(color, [{port, 8080}, {host, "localhost"}])   % missing
```

If a setting is missing, the program uses a default value, and that's fine.

Last week, it wasn't. A disk had a fault, and the settings were damaged. Some were no pairs any
more, and once, there was an error message instead of the list. `find` said `missing`, and the
program ran for three days with the default password.

Write a `find` that never says `missing` unless it's true.

## The interface

```erlang
find(Name, Settings)   % {ok, Value} or missing
```

If a name is there twice, the first one counts. What comes after it doesn't matter.

Search for: fail fast.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/05`.
