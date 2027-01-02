# Exercise 08: After Goodbye

## What you're learning

You know all the notation now. From here on, you also choose how to represent things.

## The problem

Someone visits a chat server. Their program sends these events:

- `{hello, Name}` comes first, and only once. Now they're in the lobby.
- `{join, Room}` takes them from the lobby into a room.
- `{say, Text}` is for the room that they're in.
- `leave` brings them back to the lobby.
- `bye` ends the visit, from the lobby or from a room. Nothing comes after it.

Given the events of a visit, say what was said:

```erlang
said([{hello, ann}, {join, kitchen}, {say, "hi"}, leave, bye])   % [{ann, kitchen, "hi"}]
```

An event at the wrong time means that one of the two programs has a bug. Then yours must stop, and
show the event. The visit may still be going on, so the list can end anywhere.

There are 5 events, and many wrong times. Find a way in which you can't forget any of them.

## The interface

```erlang
said(Events)   % [{Name, Room, Text}], oldest first
```

Search for: finite state machine.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/08`.
