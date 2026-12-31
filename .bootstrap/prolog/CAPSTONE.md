# Prolog Capstone — Protocol Breaker

**Status: designed, with a working prototype in `prototype/`. Not built yet.**

Give the tool a security protocol, written the way textbooks write them, and say what it's
supposed to guarantee. The tool looks for a way that an attacker can break the guarantee,
using nothing but messages.

```
# Needham-Schroeder public key, 1978
A -> B: {Na, A}pk(B)
B -> A: {Na, Nb}pk(A)
A -> B: {Nb}pk(B)

secret Nb of B
```

```
BROKEN: secret Nb of B
 1. alice sends    {Na, alice}pk(eve)
 2. bob   accepts  {Na, alice}pk(bob)       eve uses: Na from step 1, alice, pk(bob)
 3. bob   sends    {Na, Nb}pk(alice)
 4. alice accepts  {Na, Nb}pk(alice)        eve uses: step 3 unchanged
 5. alice sends    {Nb}pk(eve)
```

Alice starts an honest conversation with Eve. Eve uses it to convince Bob that he's
talking to Alice, and she learns Bob's secret. Nobody's encryption is broken. The protocol was
published in 1978 and had been "proved" correct. Gavin Lowe published this attack in 1995. The
prototype finds it in about 20,000 steps of work, a few milliseconds.

## Why this capstone

**It's the kind of problem Prolog is for.** Eve can send infinitely many messages, so you
can't try them all. But a message that Bob will accept has a known shape with a few holes in
it. Leave the holes open, carry on, and fill one only when something depends on it. In most
languages you'd build that machinery first. Here it's how variables work.

**The old way fails here too.** The first instinct is to generate messages and try each one.
Students have done exactly that in 08/10, and watched it slow down.

**It needs every aspect.**

| Aspect | What it contributes |
|--------|---------------------|
| 01 Facts and rules | What Eve can do, stated as rules |
| 02 Terms with holes | What each player accepts, including things its designer never meant |
| 03 Lists | Every order of events |
| 04 Backtracking | Shortest attack first, and what Eve can read and build |
| 05 Grammars | Read a protocol, and print an attack in the same notation |
| 06 Constraints | Timestamps, and how long an old key can be kept alive |
| 07 Programs as data | Goals that wait, and an explanation for each step |
| 08 Searches that finish | Skipping equal orders, and a slow attacker to check against |

**It's useful to a vulnerability researcher.** The approach is that of Millen and Shmatikov's
protocol analyzer (2001), a short Prolog program. The NRL Protocol Analyzer was also
written in Prolog, and ProVerif works on the same kind of rules. Clojure's capstone looks for
bad patterns in code, Haskell's for inputs that crash it. This one finds mistakes that are
there before any code is written.

**It isn't another evaluator.** Nothing here runs a program.

## What it finds

Every row comes from running the prototype.

| Protocol | Result | The mistake |
|----------|--------|-------------|
| Needham-Schroeder public key (1978) | Broken: secrecy, and who Bob is talking to | Message 2 doesn't say who sent it |
| The same, with Lowe's fix | No attack found | |
| Otway-Rees (1987) | Broken: Alice encrypts with a key that Eve knows | The names from message 1 are accepted as a *key* |
| Needham-Schroeder shared key (1978), after an old key leaked | Broken: Bob accepts the old key | Nothing in message 3 is new |
| Wide-mouthed frog (1989), simplified | Broken: Bob accepts a key 11 minutes old, although no message may be older than 5 | The server renews the timestamp on anything it's sent |

The attacks are all published, and the Security Protocols Open Repository describes
them. Tell students two things. The frog's attack only works on the simplified version found in
textbooks, because the original paper adds checks that stop it. And in Otway-Rees, whether a
name can pass for a key depends on how messages are encoded.

## The notation

The README explains every term here in a sentence, with no cryptography: encryption is a locked
box, and a key opens it.

- `A -> B: message`. `A` starts, `B` answers and `S` is a server.
- `X, Y` is a pair, `{X}K` is encryption, `pk(A)` is A's public key and `k(A,S)` is a key that
  only A and S share.
- `now` is the sender's current time. Eve can guess times, so they're never secret.
- Any other name is a fresh secret, made by the first player that sends it.
- `secret Nb of B`, `B trusts A on Nb` and `recent Kab for B within 10` are claims.
- `window 5`, `servers 3` and `leaked Kab` set the scene.

## The 8 milestones

Each has its own tests and can be run separately. Line counts are the prototype's.

### Milestone 1 — Load a protocol

Turn a file into steps, claims and settings. Reject files with a claim about a name
that never appears, or an unknown player, and name it. *Uses 05/10.*

### Milestone 2 — What each player sees (19 lines)

Turn the shared story into one script per player: what it sends, and what it accepts. A
value it can't know yet is a hole. A part that it can't open is a hole too, but it's passed on
unchanged later. *Uses 02/09, 02/10.*

Tests compare whole scripts. In Otway-Rees, Bob must forward Alice's sealed part without
looking inside. No attack in the examples depends on this, so test it directly.

### Milestone 3 — What Eve can do (18 lines)

Extend 04/10 to the full notation: public keys, shared keys, leaked messages, and keys that
are themselves made of several parts. A key still unknown to a player was chosen by Eve, so she
can open what's locked with it. *Uses 04/10.*

### Milestone 4 — Decide as late as possible (12 lines)

Given messages that Eve must produce, find what the holes could be, and leave open whatever
doesn't matter. This is the heart of the tool. *Uses 07/10.*

Tests: a message with only holes stays open. One with a sealed part can only be a replay. Every
way to do it is found, not just the first.

### Milestone 5 — Find an attack (24 lines)

Try every order in which the players can receive messages, with the fewest messages first,
and check the claim `secret`. Players send as soon as they can, because that never hurts Eve.
*Uses 04/08, 08/08.*

Tests cover both Needham-Schroeder versions and check the *length* of the attack. With some
planted bugs, Eve still wins, but in five messages instead of two.

### Milestone 6 — Who are you talking to? (part of 33 lines)

`B trusts A on Nb` means: if Bob finishes, believing he's talking to Alice, then Alice really
was talking to Bob, with the same `Nb`. Compare with "identical", not "could be equal".
Otherwise a hole hides the attack. *Uses 02/07, 04/05.*

### Milestone 7 — Time

Give every event a time, and check `recent`. The answer includes a schedule: the frog's attack
takes 11 minutes and three visits to the server. With two visits, no attack is found.
*Uses 06/10.*

### Milestone 8 — Explain it, and earn trust (35 lines)

For each message a player accepts, say what Eve used to make it. Then check the tool in two
ways: *Uses 07/05, 08/09, 08/10.*

- **Every attack is real.** Replay it with the holes filled in, using only milestone 3.
- **It misses none** that 08/10's slow attacker finds, on many small protocols.

As in Haskell, students' checks are graded against broken versions of the tool.

## What "no attack found" means

Not "secure". The tool plays one run of each role, with Eve as an outsider or as the
person that Alice calls, plus as many servers as the file asks for. It assumes that encryption
is perfect. An attack that needs more runs is missed. The README must say this next to
the first example, and milestone 8's report should state what was searched.

## What the prototype showed

`prototype/finder.pl` is about 180 lines. See `prototype/README.md` to run it.

- **It agrees with an independent check.** `brute.py` is written in Python, shares no code with
  it and tries concrete messages. On 3,100 random protocols, both gave the same verdict every
  time, and every attack passed the replay.
- **That comparison found a gap in the definition.** On the first 1,600 protocols there
  were six differences, all from one question: is a value that Bob *received* his secret before he
  finishes? Now it counts only once he does.
- **The tests must be varied.** Of 16 planted bugs, the example protocols catch 9 by their
  verdict and 2 more by the attack's length. Comparing 1,400 random protocols catches another
  4, but forwarding a sealed part differs on only one of them, and without the occurs check a
  search never ends. Test both directly, in milestones 2 and 4. The last bug, events out of
  order, needs a direct test in milestone 7.
- **Names must not carry meaning.** Timestamps were first "any name starting with T", so a
  secret called `Text` was reported as broken. That's why there's `now`.
- **Small numbers matter.** See the note about domains in `ASPECTS.md`.

## Tests

One test file per milestone. All must pass on the reference and fail on the starter. The
slowest prototype example takes about a second, so a 10-second limit leaves room.

The student's own code from the aspects is used by default. `--use-solutions` swaps in
the reference versions.

## Out of scope

Listed in the capstone README as "Where to go next":

- Several runs of each player. This finds more attacks, and the search grows quickly.
- Algebra, such as Diffie-Hellman or XOR, where different terms are equal.
- Proving that there's no attack at all. That's what ProVerif and Tamarin do.
- Passwords that can be guessed.
