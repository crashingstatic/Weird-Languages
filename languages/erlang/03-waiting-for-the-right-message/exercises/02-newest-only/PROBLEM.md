# Exercise 02: Newest Only

## What you're learning

So far, whoever had nothing in the mailbox had to wait. Now you can also give up.

## Notation

```erlang
receive
    {letter, Text} -> {read, Text}
after 60000 -> no_mail            % no letter has come for a minute. The number is in milliseconds
end
```

## The problem

A sensor sends 100 temperatures a second, such as `{temperature, 21}`. A display shows them. But it needs a
tenth of a second to draw one, so after an hour, it shows what was true 54 minutes ago.

Before the display draws, it should take the newest temperature that has arrived by now, and forget about
the older ones. And it mustn't lose any time, because it's slow enough already.

- `newest` is for a display that shows `Last` at the moment. If nothing new has come, that's still right.
- `next` is for one that has nothing else to do. It waits until something comes.

The display also has a button, and its messages are for somebody else.

## The interface

```erlang
newest(Last)   % the newest temperature that has arrived by now, or Last if there's none
next()         % waits for a temperature if there's none, and returns the newest
```

## Run the tests

From `languages/erlang/`:

```bash
./check 03/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/02`.
