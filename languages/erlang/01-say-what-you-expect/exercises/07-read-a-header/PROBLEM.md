# Exercise 07: Read a Header

## What you're learning

Every binary format begins with a header: a few fields, a few bytes each. This is how a sensor
sends a temperature:

```
byte   0          1                          5              7
       +----------+--------------------------+--------------+
       |  sensor  |           time           |   degrees    |
       +----------+--------------------------+--------------+
```

And this is how you take it apart in C, if you've already checked that there are 7 bytes:

```c
uint8_t  sensor  = p[0];
uint32_t time    = (uint32_t)p[1] << 24 | p[2] << 16 | p[3] << 8 | p[4];
uint16_t degrees = p[5] << 8 | p[6];
```

## Notation

A **binary** is a row of bytes. In Erlang, the drawing is the code:

```erlang
<<Sensor, Time:32, Degrees:16>> = Bytes
```

- The number after the colon is the size in bits. Without one, it's a single byte.
- `Name/binary` is a piece of the row, and not a number. `Name:10/binary` is a piece of 10 bytes.
  Without a size, it can only be the last one, and gets everything that's left.
- The whole row must fit, or it's no match.
- On the other side, the same notation builds a binary: `<<3, 21:16>>` is the bytes 3, 0 and 21.
  Put a calculation in parentheses: `<<(N + 1):16>>`.
- `<<"hi">>` are the two bytes of the text `hi`, and `byte_size(<<"hi">>)` is 2.

## The problem

Here's another format. A packet has a version, a type, a length, and then its body:

```
byte   0           1          2               4
       +-----------+----------+---------------+-------- ... -+
       |  version  |   type   |    length     |     body     |
       +-----------+----------+---------------+-------- ... -+
```

The version is always 1. The length says how many bytes the body has, and the packet ends with its
body.

- `read` takes such a packet apart. If the bytes aren't exactly one correct packet, it returns
  `error`.
- `write` makes one. If there can't be such a packet, it stops.

`read` needs two clauses, and no calculation.

## The interface

```erlang
read(<<1, 7, 0, 2, "hi">>)   % {ok, 7, <<"hi">>}
write(7, <<"hi">>)           % <<1, 7, 0, 2, "hi">>
```

Search for: Erlang bit syntax.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/07`.
