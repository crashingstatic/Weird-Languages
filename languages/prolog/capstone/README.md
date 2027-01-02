# Capstone: Protocol Breaker

Give this tool the description of a security protocol, and it works out how to break it.

```
# Needham-Schroeder public key, 1978
A -> B: {Na, A}pk(B)
B -> A: {Na, Nb}pk(A)
A -> B: {Nb}pk(B)

secret Nb of B
B trusts A on Nb
A trusts B on Na
```

Alice and Bob want to be sure that they're talking to each other. Each of them makes up a new
secret (`Na` and `Nb`), and sends it in a box that only the other one can open. It takes three
short messages, and it was published in 1978. In 1995, Gavin Lowe found out that it's broken.
Your tool will find that too:

```
$ ./check --run capstone/protocols/ns.txt
secret Nb of B: BROKEN
   1. alice    sends   {Na, alice}pk(eve)
   2. bob      accepts {Na, alice}pk(bob)
        Eve uses Na from 1
   3. bob      sends   {Na, Nb}pk(alice)
   4. alice    accepts {Na, Nb}pk(alice)
        Eve uses {Na, Nb}pk(alice) from 3
   5. alice    sends   {Nb}pk(eve)
      Eve knows Nb.
```

Alice calls Eve, which is allowed. Eve uses that to pose as Alice, and Alice herself opens Bob's
box for her. Nobody told the tool about this trick. It only knows what each player accepts, and
what Eve can do.

In [`nsl.txt`](protocols/nsl.txt), which has Lowe's fix, it finds nothing. **That doesn't mean
that the protocol is secure.** The tool looks at one run of Alice, one of Bob, and as many of a
server as the file asks for. It assumes that nobody can open a box without the key. An attack that
needs more is missed.

## Why this capstone exists

Your Datalog engine found bad patterns in code, and your crash finder found bad inputs. This tool
finds mistakes in a design, before there's any code.

Eve can send infinitely many messages, so she can't try them all. In 08/10 you tried all the small
ones, and saw how quickly that gets slow. But a message that Bob accepts has a known shape, with a
few holes in it. So don't choose. **Leave the holes open, go on, and fill one only when something
depends on it.** In the Haskell capstone, you built that yourself: a machine whose values were
formulas, and a solver. Here, it's how variables work.

You've already written most of the parts:

| Aspect | What it contributes |
|--------|---------------------|
| 01 Facts and rules | What Eve can make, as rules |
| 02 Terms with holes | What each player accepts, including things that nobody thought of |
| 03 Lists | Every order in which things can happen |
| 04 Backtracking | The shortest attack first, and what Eve can read |
| 05 Grammars | Reading a protocol, and printing an attack in the same notation |
| 06 Constraints | Times that aren't known yet |
| 07 Programs as data | Goals that wait, and proofs that say what Eve used |
| 08 Searches that finish | Skipping orders that are the same, and a slow attacker to compare with |

## The notation

You don't need to know any cryptography. Encryption is a locked box, and a key opens it.

| In the file | Meaning |
|-------------|---------|
| `A -> B: M` | A sends M to B. `A` starts, `B` answers, and `S` is a server that both trust |
| `X, Y` | two things, one after the other |
| `{X}K` | X in a box, locked with K |
| `pk(A)` | A's public key. Everyone can lock a box with it, and only A can open it |
| `k(A,S)` | a key that only A and S have |
| `now` | the time when the message is sent. Eve can guess times, so they're never secret |
| any other name | a new secret. The first player who sends it makes it up |

These are claims, and the tool tries to break each of them:

| Claim | Meaning |
|-------|---------|
| `secret Nb of B` | Eve never learns the Nb that Bob made, or that he had when he was done |
| `B trusts A on Nb` | when Bob is done, Alice has really taken part, talking to Bob, with the same Nb |
| `recent Kab for B within 10` | when Bob is done, his Kab is at most 10 minutes old |

A claim only counts for players who don't talk to Eve on purpose. If Alice calls Eve and tells her
a secret, nothing is broken.

And these set the scene:

| Setting | Meaning |
|---------|---------|
| `window 5` | a player accepts a time that's up to 5 minutes old. Without this line, it can be any age |
| `servers 3` | the server answers up to 3 times. Without this line, it's once |
| `leaked Kab` | an old message, from before everything else, that Eve knows |

## The 8 milestones

| # | File | What you build |
|---|------|----------------|
| 1 | [`01-load`](01-load/starter.pl) | Read a protocol, and reject one that makes no sense |
| 2 | [`02-scripts`](02-scripts/starter.pl) | What each player sees, with holes for what it can't know |
| 3 | [`03-eve`](03-eve/starter.pl) | What Eve can read and make |
| 4 | [`04-wait`](04-wait/starter.pl) | Decide as late as possible. **This is the heart of the tool** |
| 5 | [`05-attack`](05-attack/starter.pl) | Every order of events, and the secrets that Eve learns |
| 6 | [`06-trust`](06-trust/starter.pl) | Players who are wrong about who they're talking to |
| 7 | [`07-time`](07-time/starter.pl) | Old messages, and a schedule for each attack |
| 8 | [`08-explain`](08-explain/starter.pl) | Say how an attack works, and show that the tool can be trusted |

Milestones 1, 3 and 4 don't need any other. (The tests for the others read their examples with
milestone 1.)

## Working on the capstone

Edit `starter.pl` in each milestone's folder. Run everything from `languages/prolog/`:

```bash
./check capstone/3                    # one milestone
./check capstone                      # all of them, summary only
./ask capstone/3                      # load a milestone, and ask it questions
./check --use-solutions capstone/3    # with the reference version of everything before it
```

The tests use your own exercises. If an old bug gets in the way, `--use-solutions` swaps in the
reference version of every exercise and every earlier milestone.

Each starter says what its predicates mean. You decide on everything else, including which helpers
you need. Two files are given: [`plays.pl`](plays.pl) for bookkeeping that several milestones
share, and [`main.pl`](main.pl), which prints the results. In `./ask`, you can also use the files
in [`protocols/`](protocols/), for example with `example(ns, Protocol)`.

When all milestones pass, run your tool on a file:

```bash
./check --run capstone/protocols/frog.txt
```

Then write your own protocol. It's harder than it looks.

### Milestone 1: Load a protocol

`load(Text, Result)` turns a file into `ok(protocol(Steps, Claims, Settings))`. Steps and claims
look as they do in 05/10. New here are the claim `recent('Kab', 'B', 10)` and the settings
`window(5)`, `servers(3)` and `leaked(Message)`.

There are two other results:

- `mistake(Line)`: the first line that isn't a step, a claim, a setting, a comment or empty.
- `unknown(Name)`: every line is fine, but one is about something that it can't be about. If there
  are several, take any of them.

What's unknown? A player other than A, B and S, in a step, a key or a claim. A player in a claim
who takes no part. A name in a claim that isn't in any message this player sends or gets. A name
in a leaked message that isn't in any step. And `now`, in a claim or a leaked message, because it
isn't one particular value.

Why so strict? If a tool says "no attack found", you want to be sure that it was looking for
something. With a typo in a claim, it wouldn't be.

05/10 can already read the old kinds of lines. To 05/10, one line is a short file.

### Milestone 2: What each player sees

The file tells the story from above. But Bob never sees "Alice sends Na". He sees a box, opens it,
and finds *something*. In 02/09 you wrote such scripts by hand. `script(Steps, Player, Script)`
makes them.

Script is `script(Run, role(Run, Player, Names, Events))`, a template for `new_run` from 02/10.
This is Bob's in `ns.txt`, with 2 for the Run:

```
$ ./ask capstone/2
?- example(ns, protocol(Steps, _, _)), script(Steps, 'B', script(2, role(_, _, _, Events))).
Events = [event(2, T1, recv(enc(pair(Na, A), pk(B)))),
          event(2, T1, send(enc(pair(Na, n('Nb', 2)), pk(A)))),
          event(2, T2, recv(enc(n('Nb', 2), pk(B))))]
```

(Prolog has its own names for the holes, and it prints the Steps too.) The rules are:

1. `A` and `B` start as holes. Who they are is decided later. `S` is always `server`.
2. A name that the player sends first is a new secret, `n('Nb', Run)`. A name that it gets first is
   a hole. After that, the same name is always the same thing.
3. If a player gets a box, can it open the box? It can if the key is its own public key, or a
   shared key with its name in it, or a plain name such as `Kab`. For a key with several parts,
   it needs all of them.
4. **A box that it can't open is a hole**, because it can't tell what's inside. If the same box is
   sent on in a later step, that's the same hole.
5. The second part of an event is its time. A player answers at once, so a reply has the same time
   as the message before it.
6. If a player sends `now`, that's `time(T)`, with the time T of this event. If it gets `now`,
   that's `time(X)` with a new hole, because the message can say anything.

Names is a list of `Name=Value`, for everything that the player knows in the end. That includes
`'A'=...`, `'B'=...` and `'S'=server`. For each `now` that the player got, there's a
`now(T)=time(X)`: at the time T, it read X. Milestone 7 needs that.

Boxes go into the list as well, if you want. It's a convenient place to remember them.

### Milestone 3: What Eve can do

This is 04/10, with three changes.

**There are holes now.** A hole in a message is something that a player accepted without knowing
what it is. It came from Eve, so she can make it. If it's a key, she knows that key, and can open
the box. But never fill a hole in here. If it's possible that two things are the same, that's a
decision, and decisions are for milestone 4. Aspect 02 has the right way to compare them.

**There are more keys.** Eve can open `pk(eve)`, and any `k(X, Y)` if one of the two is `eve`. She
can also open a box if she can make its key, even if the key has several parts. She can never open
a box that's locked with someone else's public key, although she can lock one.

**Keep only what matters.** `pieces(Heard, Pieces)` is what Eve can read, without everything that
she could make from the rest. No pairs, since she has both parts. No names or times. No box if she
has what's inside *and* the key. What's left is secrets, and boxes that she can only pass on:

```
$ ./ask capstone/3
?- pieces([pair(alice, n('Na', 1)), enc(n('Na', 1), pk(bob)), enc(n('Nb', 2), k(alice, bob))], Pieces).
Pieces = [enc(n('Nb', 2), k(alice, bob)), n('Na', 1)].
```

That's not only tidy. If Eve has two ways to do the same thing, the search will try both, and then
everything after them twice. Without this step, the reference solution needs more than 50 times
as much work for `frog.txt`.

`can_make(Heard, Message)` answers yes or no, as in 04/10. Eve can also make every `time(_)`.

### Milestone 4: Decide as late as possible

`possible(Goals, Waiting)` gets a list of goals. `make(Message, Pieces)` means that Eve has to make
Message out of these Pieces. Find out what the holes in the messages have to be, and leave
everything open that doesn't matter.

There are only two ways to make something. Either it's one of the pieces, or Eve puts it together
from its parts. Write that down as rules, as in 04/10. If you ask Prolog directly, a hole is a
problem: it will try every message there is. But in 07/10, you wrote a `solve_waiting` that lets
goals wait. What does `make` have to wait for? This is how it should look:

```
$ ./ask capstone/4
?- possible([make(pair(X, Y), [n('Na', 1)])], Waiting).
Waiting = [make(X, [n('Na', 1)]), make(Y, [n('Na', 1)])].
?- possible([make(enc(X, k(alice, bob)), [enc(n('Nb', 2), k(alice, bob))])], Waiting).
X = n('Nb', 2),
Waiting = [].
```

In the first, X and Y can be anything that Eve can make, and nobody has asked yet. In the second,
she can't lock such a box herself. So it's one that she's heard, and that fills in X.

- Find *every* way, not just the first. Eve may need another one later.
- Goals can share holes, and they can have different pieces. What Eve sent first, she had to make
  from what she'd heard by then.
- Eve can always make names (`alice`, `bob`, `eve`, `server`), public keys, times, and any shared
  key with `eve` in it.
- `has` is given in the starter, and its comment says why.

[.solutions/old-way.pl](04-wait/.solutions/old-way.pl) fills every hole with every small message,
as 08/10 did. It answers more than half of the tests. Look at which ones it fails.

### Milestone 5: Find an attack

`play(Protocol, Play)` finds everything that can happen, and `learned(secret(N, Player), Play)`
checks whether Eve knows the secret. A play is `play(Roles, Trace, Left, Waiting)`, and
[`plays.pl`](plays.pl) says what these are. It also gives you `cast`, for who takes part. Start
with this:

- Each run is a list of events, like the threads in 03/10. The leaked messages are one more, with
  things that Alice sent in an older run.
- **All that's sent goes to Eve, and all that arrives comes from her.** To accept a message is one
  more goal for milestone 4, with the pieces that Eve has at this point. The goals that wait come
  along. A hole that's filled now may belong to a message that she sent long ago.
- Sending and accepting can happen in many orders. Which of them can you leave out, because another
  one is at least as good for Eve?
- Plays with fewer accepted messages come first. `shortest` from 04/08 does that. The most that
  makes sense is what one cast of players can accept.
- A server that starts doesn't know who it's talking to. When it accepts its first message, `A` and
  `B` become one of `alice`, `bob` and `eve`.
- Servers that haven't started are all the same. If it doesn't matter which one starts, let it be
  the first. It's the idea of 08/08: don't look at the same thing twice.

When has Eve learned a secret? The player has to be `honest`, which means that it isn't talking to
Eve. A value that the player made itself is its secret at once. A value that it was sent only counts
when it's `finished`. Then ask milestone 4 whether Eve could make this value too, *together with*
everything that still waits.

### Milestone 6: Who are you talking to?

`fooled(trusts(Me, You, N), Play)` is true if an honest player Me is finished, but You wasn't there.
"There" means that some run of You has the same A, the same B and the same N. It doesn't have to be
finished.

What's "the same"? If Bob's Na is still a hole, it *could* be Alice's. But Eve could just as well
put something else there, and Bob wouldn't notice. That's an attack. 02/07 has the word for it.

This is the smallest milestone. The search from milestone 5 doesn't change at all.

### Milestone 7: Time

The wide-mouthed frog is a protocol from 1989. Alice sends a new key to a server, with the current
time, and the server passes it on to Bob, *with the current time*. Nobody accepts a message
that's older than 5 minutes. So how old can Bob's key be?

```
$ ./check --run capstone/protocols/frog.txt
recent Kab for B within 10: BROKEN
   1. minute 0   alice    sends   alice, {minute0, bob, Kab}k(alice,server)
   2. minute 0   server 1 accepts alice, {minute0, bob, Kab}k(alice,server)
        Eve uses {minute0, bob, Kab}k(alice,server) from 1
   3. minute 0   server 1 sends   {minute0, alice, Kab}k(bob,server)
   4. minute 1   server 2 accepts bob, {minute0, alice, Kab}k(bob,server)
        Eve uses {minute0, alice, Kab}k(bob,server) from 3
   5. minute 1   server 2 sends   {minute1, bob, Kab}k(alice,server)
   ...
   8. minute 11  bob      accepts {minute6, alice, Kab}k(bob,server)
```

Eve gives the server's message back to the server, as if Bob had sent it. Each time, it gets a new
timestamp.

The times are holes, and they've been there since milestone 2. What arrives at Bob says
`time(X)`, and if Eve passed on a message from the server, X *is* the T of the event in which the
server sent it. So `schedule` doesn't have to follow any messages. It only adds constraints:

- The events are in order, from 0 to Last. Several can happen in the same minute.
- For each `now(T)=time(X)` in the Names of a role: X isn't later than T, and with `window(Max)`,
  it's at most Max minutes earlier. X is also between 0 and Last.
- Times has the T of each event, and each of these X.

`attack(Protocol, Claim, Play)` puts everything together. It finds plays that break any of the three
kinds of claims, shortest first, and fills in the times, as early as possible. For
`recent(N, Player, Max)`: an honest player is finished, its N is `n(_, Run)`, and more than Max
minutes have passed since that Run first sent it. If N isn't that, there's nothing to
measure.

How long does the clock have to run? Too short, and you miss an attack. Too long, and the search
takes forever, as in aspect 06. What's enough for each kind of claim?

**About the frog.** This version is the one in textbooks. The original has more checks, and they
stop this attack.

### Milestone 8: Explain it, and earn trust

In the Haskell capstone you had `everyCrashIsReal` and `noCrashIsMissed`. You'll check both here as
well, but first, say how an attack works.

`explain(Play, N, Sources)`: number N in the trace is a message that someone accepts. What did Eve
use for it? Sources is a list of `Piece-K`, for each piece she needed that she couldn't have made
up, without repeats. K is the number of the first event after which she had it. If there's a hole,
she can put `eve` there.

You don't have to search for the answer. `why` from 07/05 gives you a proof of
`make(Message, Pieces)`, with the rules of milestone 4. The module with these rules is called
`capstone_wait`. Look at a proof in `./ask`, and at what's at the bottom of it.

`real(Claim, Play)` goes through a play again, with `eve` in every hole. It uses only
`can_make`, and nothing from milestones 4 to 7. Can Eve really make each message that's accepted,
from what was sent *before*? If the claim is about a secret, can she make that in the end?

`slowly(Claim, Steps)` asks the attacker from 08/10, for a claim `secret(N, Player)`. Let it build
messages with a size of up to 3, from `alice`, `bob`, `eve`, `server` and the three public keys.
Use `cast` for the runs, with no settings. `break_in` wants to *finish the first run*, and you want
to know whether Eve gets a secret. How could a run look that only finishes if she has it?

`disagreement(Tool, Claim, Items, Steps)` finds a protocol for which Tool and `slowly` give
different answers: the shortest, with at most 3 steps, and all of them from Items. This is 08/09.

As in the Haskell module, your checks are tested too. They have to accept your tool, and catch
several broken ones.

**What these checks found.** The reference solution has a mistake, too. Milestone 3 says that a
hole in the place of a key is a key that Eve knows. But what if she filled it with `pk(bob)`? She
can make that, and she can't open the box. So a play can be wrong, and
[`false-alarm.txt`](protocols/false-alarm.txt) has one. `real` rejects it, `main.pl` asks for the
next one, and that's a real attack. It takes four accepted messages instead of two.

And how much was it worth to wait? For the 85 small protocols in the test, `attack` needs about 0.5
million steps of work, and `slowly` needs almost 15 million. That's with a size of up to 3. The
attack on `ns.txt` needs messages with a size of 5.

## If a test takes 10 seconds

Then it stops, and it probably would never have ended. The usual reasons:

- **Milestone 4:** a goal about a hole doesn't wait. Or a message has become a part of itself,
  because a rule other than `has` uses the same variable twice in its head.
- **Milestone 5:** Eve has several ways to do the same thing. Check with `./ask` whether milestones
  3 and 4 give the same answer more than once.
- **Milestone 7:** Last is much larger than it has to be.
- **Milestone 8:** `slowly` builds messages that are larger than 3.

## When you're stuck

Each milestone has a complete version in its `.solutions/` folder, checked into git and not hidden.
[These notes](.solutions/README.md) say which aspect each part comes from. The dot is a nudge, not a
lock.

## Where to go next

None of this is needed, and all of it is real:

- **The other files.** In [`otway-rees.txt`](protocols/otway-rees.txt), Alice ends up using names
  that everyone knows as a key. Whether that works against a real program depends on how it encodes
  messages. [`ns-shared.txt`](protocols/ns-shared.txt) shows why it's not enough to throw old keys
  away.
- **More runs.** Let Alice and Bob each take part twice. This finds more attacks, and the search
  grows quickly.
- **Keys with rules of their own.** In Diffie-Hellman, two different-looking terms can be the same
  key. Now the comparison from milestone 3 isn't enough.
- **Passwords.** Eve can guess them, if she has something to check her guess against.
- **Prove that there's no attack.** [ProVerif](https://proverif.inria.fr) and
  [Tamarin](https://tamarin-prover.com) can do that for many protocols, with any number of runs.
  ProVerif's rules for the attacker look a lot like yours.
- **The paper.** Jonathan Millen and Vitaly Shmatikov, *Constraint Solving for Bounded-Process
  Cryptographic Protocol Analysis*, 2001. Their tool is a short Prolog program, and yours works the
  same way.
