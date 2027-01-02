# Exercise 10: Conversation

## What you're learning

From here on, the course builds a small chat server, the **relay**. This is its first piece: what
happens when somebody connects.

## The problem

Everything is a packet of type 1, in both directions, and its body is text. That's the format of
`read_a_header` (01/07) and `frames` (01/10). The greeting goes like this:

```
relay                           Ann's program
  "name?"          ----->
                   <-----       "ann"
  "password?"      ----->
                   <-----       "1234"
  "welcome, ann"   ----->
```

If the password is wrong, the relay says `no` instead, and it's over.

In C, or in JavaScript, a server for 10,000 clients often has one loop, which hears from all of them. While
Ann is typing, it has to do something else. So somewhere there's a table that says how far each of them
has come:

```c
switch (client->state) {
case WANTS_NAME:     save_name(client, data); say(client, "password?"); client->state = WANTS_PASSWORD; break;
case WANTS_PASSWORD: ...
```

The simple drawing above has become a drawing of states, and each new question makes it larger. Write a
`greet` that reads like the script instead. It runs in a process of its own for each client, and that
process gets what the client sends:

```erlang
{bytes, <<1, 1, 0, 3, "an">>}     % a piece of any size, as in 01/10
```

Three things that will happen:

- Some programs send their name, the password and their first chat message at once, without waiting
  for the questions. Nothing of that may get lost.
- Checking a password can take long. Somebody else's server does that.
- The process gets other messages, too. They're for whoever comes after `greet`.

## The interface

```erlang
greet(Send, Check)          % {welcome, Name, Packets, Receiver}, or goodbye
```

- `Send(Bytes)` sends bytes to the client.
- `Check(Name, Password)` is `true` or `false`. Both are binaries, such as `<<"ann">>`.
- `Packets` are the packets that came after the password, oldest first, and `Receiver` is what's needed to
  receive more with `frames:feed`.
- If the client sends anything that isn't a packet of type 1 before the greeting is over, one of the two
  programs is broken.

Search for: process per connection.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/10
```

This one uses your 01/10. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 03/10`.
