# Exercise 01: Take Turns

## What you're learning

So far, your programs did one thing after the other. From here on, several parts run at the same time.
Each of them is a **process**. Two processes share nothing, not even a variable. All that one can do
to another is send it a message.

## Notation

```erlang
Kitchen ! {order, soup}         % sends a message, and goes on at once

receive                         % waits until there's a message that fits
    {order, Dish} -> cook(Dish);
    closed -> go_home()
end
```

- `Kitchen` is the address of a process, called its **pid**. Any value can be a message.
- `receive` chooses like `case`, and its result is that of the clause it chose.

In the starter, `spawn(Fun)` starts a process that runs `Fun`, and returns its pid. The process ends
when `Fun` does.

## The problem

Two processes count together. One knows the odd numbers, and the other the even ones. Each says its own
numbers, and together it must sound like 1, 2, 3, 4 and so on.

Both run the same function, `player`. What they say to each other is up to you. Any message will do, but
not at any time.

`Say` is a function that says a number aloud. The test brings its own. In `./ask`, you can use this one:

```
1> count(10, fun(N) -> io:format("~p~n", [N]) end).
```

## The interface

```erlang
count(Last, Say)   % starts both players, who count to Last. Returns their pids: {Odd, Even}
```

## Run the tests

From `languages/erlang/`:

```bash
./check 02/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/01`.
