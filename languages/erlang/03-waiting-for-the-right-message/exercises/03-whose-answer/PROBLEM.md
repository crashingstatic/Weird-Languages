# Exercise 03: Whose Answer?

## What you're learning

In 02/03, Ann asked one question and waited. Now she asks several, and does something else until she
needs the answers.

## Notation

`make_ref()` returns a value that's different from every other value in the world. It's shown as
`#Ref<0.1.2.3>`, and the only thing that you can do with it is compare it.

## The problem

A weather service answers questions. This is the format, and you can't change it:

```erlang
{Asker, Label, City}     % a question. Asker is a pid, and Label can be anything
{Label, Degrees}         % the answer, with the label of the question
```

Ann wants to know by how much it gets warmer in Paris within an hour. So she asks, and after an hour, she
asks again. The service gets its data from many stations, so a later question may be answered first.

```erlang
Now = ask(Service, paris),
...                             % an hour passes, and she does something else
Later = ask(Service, paris),
answer(Later) - answer(Now)
```

Fill in the blanks. What `ask` returns is up to you.

## The interface

```erlang
ask(Service, City)   % sends the question, and doesn't wait
answer(Question)     % the degrees. Question is what ask has returned. Waits if they aren't there yet
```

## Run the tests

From `languages/erlang/`:

```bash
./check 03/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/03`.
