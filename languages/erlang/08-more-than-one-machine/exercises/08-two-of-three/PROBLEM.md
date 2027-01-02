# Exercise 08: Two of Three

## What you're learning

One copy of a value isn't enough, since its machine can fail. Three copies are safer, and they can disagree.

## The problem

A value is kept on three machines. Any one of them may be unreachable. That mustn't stop anybody, and tomorrow
it may be a different one. The machine isn't gone for good: it comes back, with whatever it knew when it left.

The line is the one from exercise 04. Everything goes through `Send(To, Message)`, and may get lost, arrive
twice, or arrive much later, in both directions. There's no damage and no lying.

- Once `write` has returned, nobody may read an older value.
- Once somebody has read a value, nobody may read an older one after that. Not even if the `write` of that value
  was never finished.
- If two machines are unreachable, `write` and `read` wait. A wrong answer would be worse.

Only one process writes, so you don't need to care about two writers at once. Several can read at the same
time.

## The interface

```erlang
start(Send)                  % starts one copy, which holds `none`, and returns its pid
write(Send, Copies, Value)   % ok. Copies is a list of three pids.
read(Send, Copies)           % the value
```

Search for: quorum, linearizability.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/08`.
