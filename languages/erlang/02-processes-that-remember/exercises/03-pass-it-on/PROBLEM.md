# Exercise 03: Pass It On

## What you're learning

A message doesn't say who sent it. So whoever wants an answer has to put an address on the question.

## Notation

`self()` is the pid of the process that runs this line:

```erlang
Me = self(),
spawn(fun() -> Me ! {hello_from, self()} end)   % two different pids
```

## The problem

Ann has questions about a library. She asks Bob, who sits at the front desk. He knows the opening hours.
Everything else, only Cat knows, and she's in the basement.

At the moment, Bob walks downstairs, waits until Cat has found the answer, and carries it back up.
Meanwhile, nobody is at the desk.

Change that:

- Bob is always ready for the next question, however long Cat takes.
- An answer that only Cat knows comes straight from her. Bob never hears of it again, and may go home.

Cat can be asked directly, too. Fill in the blanks. Several people may ask at the same time, and Ann is
only one of them.

## The interface

```erlang
cat(Answers)             % starts Cat. Answers is a map, such as #{dune => "Shelf 3"}
bob(Cat)                 % starts Bob, who knows Cat
ask(Person, Question)    % asks Bob or Cat, and returns the answer
```

`ask(Bob, hours)` is `"9 to 5"`. Every other question is a key of Cat's map.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/03`.
