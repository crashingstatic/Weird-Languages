# Exercise 07: Serial Keys

## What you're learning

A program asks for a serial number, and it has a function that checks it. In a contest (they're
called *crackmes*) you get the program, and you have to find a number that it accepts. With a
debugger you find the function. Then you sit down with a pencil and work out its inverse.

Or you write down **what the function checks**, and ask what it would accept.

## The problem

This is the function that somebody found in the crackme:

```c
bool valid(const int k[10]) {          // ten digits, 0 to 9
    int sum = 0, mix = 0;
    for (int i = 0; i < 10; i++) {
        sum += k[i];
        mix = (mix * 7 + k[i]) % 97;
    }
    return k[0] == k[1] + 7
        && k[9] == k[0] - 5
        && k[4] * k[5] == 42
        && sum == 48
        && mix == 11;
}
```

Write `key(Digits)`: it's true for the keys that this function accepts. It checks a key, it finds
keys, and it can say how many there are with a certain beginning.

There are 10,000,000,000 possible keys, so you can't try them all. The tests limit the work.

## The interface

```prolog
key(?Digits)        % ten digits
```

## Hints

- `mix` changes ten times, and in Prolog nothing changes. In milestone 2 of the Haskell capstone,
  what did the store hold after `x = a + 1; y = x * 2;`?

## Run the tests

From `languages/prolog/`:

```bash
./check 06/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/07`.

## After it passes

The C function and your program have the same five conditions, and you never thought about how to
undo them. `secret-key.txt` in the Haskell capstone was a small crackme, too. There, you had to
write the solver first.

[.solutions/old-way.pl](.solutions/old-way.pl) is the loop: go through all keys, and call the
function. Given a key it's as good as yours. Given a hole, it starts with 0000000000. Tools for
reverse engineering use an SMT solver for this, such as Z3. It knows far more kinds of facts than
`clpfd`, such as bytes that overflow. The idea is the same.
