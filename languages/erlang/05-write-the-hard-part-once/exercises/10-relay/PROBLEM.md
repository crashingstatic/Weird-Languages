# Exercise 10: Relay

## What you're learning

In 03/10, you wrote the greeting of a chat server. Here's the rest: the network, a room, and clients who do
things that nobody has planned for.

## Notation

This program tells the time to one client, and then listens to what they say:

```erlang
{ok, Listener} = gen_tcp:listen(0, [binary, {active, false}, {ip, {127, 0, 0, 1}}]),  % 0: any free port
{ok, Port} = inet:port(Listener),
{ok, Socket} = gen_tcp:accept(Listener),      % waits until somebody connects
ok = gen_tcp:send(Socket, <<"12:30">>),
{ok, Bytes} = gen_tcp:recv(Socket, 0),        % waits for a piece. {error, closed} if the client is gone
ok = gen_tcp:close(Socket).
```

- A socket belongs to the process that got it from `listen` or `accept`. When that process ends, the socket is
  closed. The owner can give it away with `gen_tcp:controlling_process(Socket, Pid)`.
- Any process that knows the socket can send, and can receive with `recv`.
- There's another way: after `inet:setopts(Socket, [{active, once}])`, the next piece comes to the owner as a
  message, `{tcp, Socket, Bytes}`, or `{tcp_closed, Socket}`.

## The problem

Everything is a packet of type 1 whose body is text, as in 03/10. Whoever connects is greeted, and your
`conversation:greet` does that. After that, they're in the room, and each text that they send is one of two
things:

- It's a key of `Commands`, such as `/time`. Then the function for it is called with their name, and the
  answer goes to them alone.
- Anything else is for the others in the room. They hear `ann: hi`, and Ann herself doesn't.

Whoever gives a wrong password hears `no`, and is disconnected.

The commands are written by other people, and you know by now what that means. Some crash, and some never
return. Checking a password can take forever. Clients send half a packet, or one of another type, or go away
in the middle of everything. **Whatever one client does, the others can go on talking.** Only whoever causes
a crash is disconnected.

Before you begin, draw the processes: who is there, who knows whom, and who should die with whom.

A colleague would like to send more than text. `term_to_binary` turns any value into bytes, and
`binary_to_term` turns them back. Find out why you can't do that with bytes from strangers.

## The interface

```erlang
start(Check, Commands)   % the port number of a new relay
```

- `Check(Name, Password)` is `true` or `false`, as in 03/10.
- `Commands` is a map, such as `#{<<"/time">> => fun(Name) -> <<"noon">> end}`.

Search for: `gen_tcp`, active and passive sockets, and the option `safe`.

**Later aspects try to break this one, and repair it.**

## Run the tests

From `languages/erlang/`:

```bash
./check 05/10
```

This one uses your 01/07, 01/10 and 03/10. If they aren't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 05/10`.
