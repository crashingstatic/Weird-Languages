# Exercise 05: Stale Partner

## What you're learning

Somebody dies and is replaced. Everybody is there again, every process answers, and the system is still
broken. This time you write all of it: the processes, and who looks after them.

## Notation

A supervisor can be a child, too. This one calls `bakery:init(ovens)`:

```erlang
#{id => ovens, start => {supervisor, start_link, [bakery, ovens]}, type => supervisor}
```

## The problem

A shop has three processes, each registered under its name:

- **`stock`** knows how many there are of each thing. When it starts, it counts them. That takes half the
  night. After that, there's one less with each sale.
- **`screen`** hangs in the window and shows these numbers. Half the city looks at it, so it can't bother
  the stock with every look. It has a copy, and answers even while the stock is busy.
- **`visitors`** counts who comes in. Nobody else knows that number.

Any of them can die at any time, and has to come back at once. Afterward, this must be true:

- The screen shows what the stock knows, now and after each further sale.
- Nobody had to start again who could have gone on. No second count because of a broken screen, and no lost
  visitors because of anybody else.

## The interface

```erlang
start(Count)   % {ok, Supervisor}. Count() goes through the shelves, and returns a map like #{bread => 10}
sell(Thing)    % ok. One less
shown(Thing)   % the number on the screen
come_in()      % ok. One more visitor
visitors()     % how many have come in
```

Search for: observer pattern, stale cache, `rest_for_one`.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/05`.
