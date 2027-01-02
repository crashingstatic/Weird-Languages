# Exercise 07: A Thousand Games

## What you're learning

You often run code that somebody else has written, and that you can't look into. Sooner or later, some of
it gets stuck.

## The problem

A website lets people play against the computer. It has thousands of games at the same time, and each has
its own rules, which somebody else has written. The rules of a game are a function: it gets the move and the
state of the game, and returns an answer and the new state.

```erlang
Hall = hall(),
add(Hall, counting, fun(up, N) -> {N + 1, N + 1} end, 0),
play(Hall, counting, up),   % 1
play(Hall, counting, up)    % 2
```

An operating system can't give each of them a thread, because a thread may take a megabyte. So most servers
share a few threads among all games. That works if whoever writes the rules promises that a move never takes
long, and never waits for anything.

Here, nobody has promised you anything. In some games, a move takes a minute, and in some, it never ends.
That's bad luck for whoever plays them. Nobody else may notice.

## The interface

```erlang
hall()                          % a place for games: a process. It's empty at first
add(Hall, Name, Rules, State)   % ok. Adds a game. Rules(Move, State) is {Answer, NewState}
play(Hall, Name, Move)          % the answer to this move
```

Every game has another name, and nobody plays a game that isn't there. If two people make a move in the same
game at the same time, both moves count, one after the other.

Search for: how much memory an Erlang process needs.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/07`.
