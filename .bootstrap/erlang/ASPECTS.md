# Erlang Aspects

**Status: built in `languages/erlang/`, all 8 aspects with 80 exercises. The human approved the plan, and
hasn't checked the built exercises yet. The capstone is still a sketch.** Where this text and an exercise differ,
the exercise is right.

This is the brief for the Erlang module: what it teaches, why Erlang, and 80 exercises in order. Claims marked ✔
were tried in Erlang/OTP 29.2.1, with the code in `prototype/`: `habits.erl` and `habits2.erl` for the exercises,
`storm.erl` and `carry.erl` for the capstone, and `platform.erl` for the rest.

---

## What this module is for

### What makes Erlang worth learning

In every language you've used, the parts of a program share their memory and their fate. If one
part gets into a state that nobody planned for, it can spoil the others or take them all down. So
you defend every line: check, catch, log, go on.

Erlang starts from the other end. **It assumes that your program has bugs that you don't know
about, and asks what happens next.** A program is thousands of small processes that share nothing.
When something makes no sense, a process dies on the spot, and another one, whose state is still
clean, is told about it and decides what to do. You write the normal case, and you write the
recovery once, somewhere else.

That's what the module should leave behind, in any language: asking "who notices when this dies,
and what do they still know?"

### The paradigm

**Haskell declares what values *are*. Prolog declares what relations *hold*. Erlang declares who
is *responsible*.** Haskell tries to prove that a failure can't happen. Erlang expects it, and
makes it survivable. Take one line that reads a setting:

| | What you write | What happens if the setting is broken |
|---|---|---|
| Java, C++ | `try`, `catch`, log, a default value | The program goes on, with a value that nobody chose |
| Haskell | `Either Problem Setting` | The compiler makes every caller deal with it |
| Erlang | `{ok, Setting} = read(Name)` | This process dies, and its supervisor starts a clean one |

Three ideas carry this, and each depends on the others:

| Idea | What it means | What it makes possible |
|------|---------------|------------------------|
| **Isolation** | A process has its own memory and its own turn on the CPU. Nothing is shared, so nothing can be left half-changed for others to find. | One part can crash or loop forever, and the rest doesn't notice. You can stop any code from outside, at any point. |
| **Messages** | The only way to affect a process is to send it a copy of something. It decides what to read, and when. | State has exactly one owner, so there are no locks. A conversation is written top to bottom, like a script. |
| **Failure is a message** | If a process dies, whoever watches it gets a message that says why. | Recovery is a separate program with a clean state. Systems repair themselves, and nobody has to foresee the bug. |

The price is that nothing is certain between processes. An answer may be late, or never come, and
a mailbox can grow without a limit. The module spends as much time on that as on the elegant part.

### What is much easier here

Every aspect has at least one exercise marked **[payoff]**. Its `PROBLEM.md` first shows what the
problem costs in a language the student knows, then asks for the Erlang version.

| Problem | Why it is hard elsewhere | What makes it easy here | Exercise |
|---------|--------------------------|-------------------------|----------|
| Undo half a batch when one step fails | Rollback code, or a transaction manager | Data never changes, so the old state is still there | 01/06, 05/05 |
| Talk to 100,000 clients at once | Callbacks, or a hand-made state machine for each | A process each. Starting 100,000 took 0.2 seconds, and 2.7 KB each ✔ | 02/07, 03/10 |
| Stop code that you didn't write | Threads can't be killed safely, and a loop never checks a flag | Kill it from outside. Nothing it touched is shared. | 04/06, 04/10 |
| Free a lock when its holder is gone | Timeouts and leases, because `finally` doesn't run if you're killed | The lock watches its holder | 04/05 |
| Survive a bug that you don't know about | Catch everything, and hope that the state is still right | Die, and start again from a state that was right | 04/04, 06/10 |
| Handle events that come too early | Buffers, flags and replays | Leave them in the mailbox until you want them | 03/01, 05/07 |
| Finish a job that takes three days, on machines that may stop at any time | A table of states, a queue, a scheduler, and code to match them up after a crash | A process is told everything in messages. Write down the answers, and any machine can carry on | Capstone |
| Find the sick part of a running system | Add logging, deploy, and wait for it to happen again | Ask any process what it's doing, and trace any function | 07/06, 07/08 |
| Change a program while it runs | Drain, restart, reconnect everyone | Load the new code, and hand it the old state | 07/07 |
| Cut a binary message into fields | Offsets, shifts and byte order | The header's diagram is the pattern | 01/07, 01/10 |

### What is unique to Erlang, and what isn't

The audience may know Go, and Java has virtual threads, so lessons must not oversell.

- **Not unique:** cheap concurrency, channels, pattern matching and immutable data. Go has the
  first two. They're taught because the rest needs them.
- **Unique among the languages this audience is likely to know:** nothing is shared, so any piece
  can be killed at any time. Death is a message that says why. Reading a mailbox out of order is
  part of the language. Supervision, tracing and live code changes come with the platform. Elixir
  has all of this too, since it runs on the same one. It also hides more of it behind macros and
  tools, and here the student should see it.

A goroutine shares its memory with the others, can't be stopped from outside, and takes the whole
program down if it panics and nobody recovers. That's why this module isn't about Go.

### What Erlang is worse at

Say this plainly in the module. Nothing checks types before you run it, so a misspelled atom is
simply another atom. Number crunching is slow. A mailbox has no limit (07/04), and two processes
that wait for each other still wait forever (03/09). Messages are copied, which costs time if
they're large. And **processes protect you from bugs, not from attackers**: any process can kill
any other, a connected machine can run anything on yours (08/01), and creating too many atoms ends
the whole system at once. ✔

### Puzzles, not exposition

**Every exercise is a puzzle.** `PROBLEM.md` describes a situation and what goes wrong in it, and
the student finds out what to do about it. It may show notation, because nobody can guess that. It
doesn't show the idea. If there's a technique with a name, it says what to search for, and not how
it works. The lines "Search for" below are those hints.

The descriptions in this brief are for authors, and many of them give the answer away. Don't copy
them into `PROBLEM.md`.

### Making the old way fail

As in the Prolog module, this is the most important rule. Someone with the habit of threads, flags
and `try`/`catch` can write all of that in Erlang, watch it work, and miss everything above.

So the tests must refuse it. **For every T2 and T3 exercise, a good solution in the style the
student already knows must pass the ordinary test and fail another.** In Prolog, the test asked a
question in a new direction. Here, **the test does something to the program**: it kills a process
halfway through, lets two clients meet at the worst moment, answers too late, or sends 50,000 jobs
at once. The tables below name the habit and what the test does.

I wrote both versions of all 56, and ran the same test on each. Every new version passes, and
every old one answers the ordinary question and fails the other. ✔ Exercises 01–03 of each aspect
are small puzzles without an old way, and have no row.

---

## How it fits with the other modules

Students have done the other three, and `PROBLEM.md` relies on it. `../COURSE_MAP.md` has the rules.

- **SICP.** Chapter 3 is about state and time, and its section 3.4 ends where this module gets
  going: several things happen at once, and nobody agrees on the order. Aspects 04, 06 and 07 have
  no counterpart there. SICP never asks what happens if a part breaks.
- **Prolog.** Erlang was first written in Prolog, and it shows: atoms, variables with a capital
  letter, clauses, and a dot at the end. But `=` fills holes only on its left side, and there's no
  way back to another choice. Students come straight from there. They can read Erlang, and have to
  unlearn the search. 01/01 to 01/03 are built on that.
- **Clojure and Haskell.** Both have shared state that's safe, with atoms and transactions. Here,
  nothing is shared. Seven exercises marked **[contrast]** show what that changes.
  `PROBLEM.md` may remind them of the old exercise, and begin where that one ended. What's different
  here belongs in `.solutions/after.md`, because it often gives the answer away. It ends with one
  question to think about.

| Problem | There | Here | Exercise | There in |
|---------|-------|------|----------|----------|
| A value may be missing | The type makes every caller deal with it | Expected absence is an answer, and anything else is a crash | 01/05 | Haskell 02/05 |
| A connection's states | Impossible states don't compile | Impossible states crash where they appear | 01/08 | Haskell 02/04 |
| Change shared state with a function | `swap!` may run your function several times | Its owner runs it once | 02/05 | Clojure 06/07 |
| A transfer between two accounts | One transaction over both | No moment when both are locked, and none when both are sure | 03/09 | Clojure 06/06, Haskell 08/06 |
| Find the bug that takes three steps | Random calls to an interface | The same, but the process is gone, because the core never needed one | 05/08 | Haskell 05/08 |
| Is this system right? | *Every* small case | A kill at *every* step | 06/10 | Prolog 08/09 |
| Combine two results in any order | A law about a type | The only way for two halves of a network to agree | 08/07 | Haskell 05/03 |

- **Capstones.** The other three are tools that examine something else: code, a program's inputs,
  or a protocol. This one is a system that has to keep running.

---

## How the exercises build on each other

Two threads run through the module, and meet in the capstone. One is a small **relay**, a chat
server with its own binary protocol, which learns to survive. The other is the machinery to
**break** such programs, again and again in the same way.

```
SURVIVE   01 past, frames ──► 03 clock, conversation ──► 04 cage ──► 05 relay ──┐
                                                                                ▼
             CAPSTONE ◄── 08 once, epochs, two of three ◄── 07 pool ◄── 06 log, supervisor
                 ▲
BREAK            └── 08 bad network ◄── 06 kill everything ◄── 05 luck, smaller failure
```

| Core piece | Built in | Used by |
|------------|----------|---------|
| The state is what the events make of it (an idea, and not a module) | 01/09 | 06/09, 07/10, capstone |
| `read_a_header`, `frames`: read and write messages, in pieces of any size | 01/07, 01/10 | 03/10, 05/10 |
| `crawl`: work that creates more work | 02/10 | 07/09 |
| `clock`: time that the test controls | 03/06 | 03/07, 06/04, 06/06, 07/05, capstone |
| `same_bug`, `cage` | 04/09–10 | 05/09, 06/08, 06/10, 07/09, capstone |
| `luck`, `shrink`: repeatable random calls, smaller failures | 05/08–09 | 07/10, 08/09, capstone |
| `bad_network`: finds the order of arrivals that breaks a promise | 08/09 | 08/10, capstone |
| `relay` | 05/10 | capstone |
| `journal`: state that survives a kill at any byte | 06/09 | capstone |
| `monkey`: kill everything once | 06/10 | capstone |
| `crew`: a pool of workers. Erlang has a module `pool` already | 07/09 | capstone |
| `once`, `epoch`, `two_of_three` | 08/04, 08/06, 08/08 | capstone |

**Their interfaces are fixed**, so that later exercises can rely on them. The folder has the module's
name, and the title in `PROBLEM.md` has the story: `06-clock` is "An Hour in a Millisecond". All
times are whole milliseconds.

| Module | Functions |
|--------|-----------|
| 02/10 `crawl` | `crawl(Work, Items, N)`: with N workers. `Work(Item)` is `{Result, MoreItems}`. Returns the results, in any order |
| 03/06 `clock` | `start()`, `now(Clock)`, `remind(Clock, Ms, Message)`: returns a reference, and sends `Message` to the caller later, `cancel(Clock, Ref)`, `pass(Clock, Ms)`: lets time pass, and returns when everyone who's due has been sent their message, in order |
| 03/10 `conversation` | `greet(Send, Check)`: runs in the calling process, which gets `{bytes, Bytes}` messages. `Send(Bytes)` sends to the client. `Check(Name, Password)` is a boolean. Returns `{welcome, Name, Packets, Receiver}`, with whatever came too early, or `goodbye` |
| 04/09 `same_bug` | `bug({Reason, Stack})`: the same term for the same bug. `groups(Reports)`: lists of reports, the longest first |
| 04/10 `cage` | `run(Fun, #{time => Ms, memory => Bytes})`: `{ok, Value}`, `{crashed, {Reason, Stack}}`, `too_long` or `too_big` |
| 05/08 `luck` | `calls(Run, Choices, Length)`: the random calls of run number `Run`. `find(Server, Choices, Runs)`: `{Run, Calls}` of the first run that crashes, or `none`. `fails(Server, Calls)`: `{Reason, Stack}`, or `no` |
| 05/09 `shrink` | `smaller(Fails, Calls)`: a shorter list for which `Fails(Calls)` is still the same bug |
| 05/10 `relay` | `start(Check, Commands)`: the port number. `Commands` is a map from `"/time"` to `fun(Name) -> Text end` |
| 06/09 `journal` | `open(File)`: `{Entries, Journal}`. `write(Journal, Entry)`: `ok`, once it's on the disk. `close(Journal)`. Only the process that opened it uses it, and an entry can be any value |
| 06/10 `monkey` | `test(System)`: `holds`, or `{broken, Step}` for the first step at which a kill breaks the promise, and `{broken, 0}` if it's broken without one. `System` is `fun(Step) -> boolean()`. Its processes call `Step()` between any two things that they do. A run may take a second |
| 07/09 `crew` | `run(Work, Jobs, #{workers => N, time => Ms, memory => Bytes, tries => N})`: `[{Job, {ok, Value}}` or `{Job, {gave_up, Why}}]`, in the order of the jobs |
| 07/10 `recorder` | `start(Pid)`, `story(Recorder)`: the messages that `Pid` was sent, oldest first. `shortest(Recorder, Server)`: the few that crash it in the same way, or `no` |
| 08/04 `once` | `start(Send, State, Handle)`: a server that does each request once. `ask(Send, Server, Question)`: asks again until an answer comes. Everything between them goes through `Send(To, Message)`, which may lose or double it |
| 08/06 `epoch` | Plain functions. `office()`, `become_boss(Office)`: `{Permit, Office}`. `store()`, `write(Permit, Value, Store)`: `{ok, Store}` or `{not_boss, Store}`, `read(Store)` |
| 08/08 `two_of_three` | `start(Send)`: a copy. `write(Send, Copies, Value)`: `ok`, once two have it. `read(Send, Copies)` |
| 08/09 `bad_network` | `find(#{nodes, sent, handle, promise})`: `holds`, or `{broken, Arrivals}`, each of which is necessary. Nodes are states, `handle(Name, Message, State)` is `{Messages, NewState}`, and no process is involved |
| 08/10 `spare_machine` | `main()`, `spare()` and `handle(Name, Message, State)`, in the form that `bad_network` takes |

**A server in this course** is a pair, from aspect 05 on: a state, and `Handle(Question, State)`, which
returns `{Answer, NewState}`.

The three rules from the other modules apply here too: core pieces come late in each aspect, later
exercises use the student's own code, and `--use-solutions` swaps in the reference versions.

---

## Aspect 01 — Say What You Expect

**SICP:** 1.1.6, 1.2.1, 2.2, 3.5.3
**Big idea:** `=` is a claim that two things match. If it's false, the program stops right there,
with the evidence. Say what you expect, and nothing about the rest.
**Why it matters:** "Let it crash" begins here. A crash at the first wrong value is useful. A
crash three functions later, or a made-up default, isn't.
**Prerequisites:** The Prolog module.
**Vocabulary:** tuple, `{ok, V}`, `badmatch`, `function_clause`, `case`, map, binary, fun.

**Keep it gentle.** This is the student's first Erlang. They know atoms, holes, clauses and
`[H | T]` from Prolog, and guards from Haskell, so 01 to 03 are about what looks the same and isn't.
Each exercise brings at most one new piece of notation, and three bring none. There are no processes yet. Binaries come late and only in whole bytes: one header with a
worked example, and nothing else until the last exercise. Fields of a few bits are an aside for
the curious, after 07.

| | New here | | New here |
|---|---|---|---|
| 01 | Tuples, and an `=` that stops | 06 | Maps |
| 02 | Clauses without a way back | 07 | Binaries, in whole bytes |
| 03 | Text in patterns | 08 | Nothing |
| 04 | Nothing: how to read a crash | 09 | Funs, folds and comprehensions |
| 05 | `case`, and `{ok, V}` | 10 | Nothing |

1. **[T1] equals-is-a-claim** — Four functions with blanks, which take an order apart. One is a
   single fact in Prolog, and takes two lines here, because only the left side of `=` has holes.
2. **[T1] one-clause-per-case** — A museum's prices, translated word for word from Prolog. Everyone
   pays 12. Two things are wrong: the order, and tests that stand in the body.
3. **[T1] skip-the-comments** — Strip the comments from a C program with two functions that call each
   other. Where does the program remember that it's inside one? This prepares 02, where a process
   remembers things in the same way.
4. **[T2] nobody-planned-for-this** — The balance after a list of deposits and withdrawals. The
   student decides nothing about other entries, and that's the solution.
5. **[T2] missing-or-broken [contrast]** — A setting that isn't there is an answer. Damaged
   settings are not. Keep the two apart.
6. **[T2] all-or-nothing [payoff]** — Batches of payments. If one payment is impossible, nothing
   of its batch happens. Nobody has to write any code for going back.
7. **[T2] read-a-header [payoff]** — Version, type, length, body. `PROBLEM.md` shows the pattern
   for another header, next to its diagram and the same thing in C. Then write one, without
   cutting off numbers.
8. **[T3] after-goodbye [contrast]** — What was said during a visit to a chat server. Five events,
   and many wrong times. Called "states, not flags" in the first draft, which gave the answer
   away.
9. **[T3] change-the-past [core]** — A balance is what its history makes of it. Now one of the old
   entries turns out to be wrong. What's the balance, and who needs a letter?
10. **[T3] frames [core]** — The packets from 07, in pieces that were cut anywhere. A wrong
    version is not the same as "not yet".

**Search for:** 04 `function_clause` · 05 fail fast · 06 persistent data structure · 07 Erlang bit
syntax · 08 finite state machine · 09 event sourcing, the module `lists` · 10 TCP message framing

| | First instinct | What the test does |
|---|---|---|
| 04 | A default branch that skips or logs | Adds an entry that nobody planned for. It must stop, and say which ✔ |
| 05 | Catch everything, and return "missing" | Damages the settings ✔ |
| 06 | Check the whole batch first, and then do it | Has payments that are possible alone and not together, or only one after the other ✔ |
| 07 | Check the sizes, and take bytes by position | Sends three bytes too many, and makes a packet whose length doesn't fit its field ✔ |
| 08 | `ready` and `closed` as flags | Says hello again after goodbye ✔ |
| 09 | Keep the balance, and add the difference | Has a later withdrawal that should have been refused ✔ |
| 10 | One read is one message | Sends one byte at a time, or a wrong version ✔ |

---

## Aspect 02 — Processes That Remember

**SICP:** 3.1, 3.4, 3.5.2
**Big idea:** State is an argument of a function that never returns. It belongs to one process,
and everybody else has to ask.
**Why it matters:** This replaces locks. There's no moment at which others can see a half-made
change.
**Prerequisites:** Aspect 01.
**Vocabulary:** process, pid, `spawn`, `!`, mailbox, `receive`, `self()`, owner, reply.

1. **[T1] take-turns** — One process knows the odd numbers, another the even ones. Fill in who
   waits for what, so that 1 to 10 come out in order.
2. **[T1] a-loop-that-remembers** — A counter with an undo button. Fill in what the loop calls
   itself with. One number isn't enough.
3. **[T1] pass-it-on** — Ann asks Bob, and only Cat knows. Ann must get her answer from Cat, and
   Bob may not wait for it.
4. **[T2] two-cash-machines [payoff]** — An account that never goes below zero, with many clients.
5. **[T2] one-ticket-each [contrast]** — Don't fetch the value, change it and send it back. Send
   the *function*.
6. **[T2] the-long-report** — One question takes long. Whoever answers doesn't have to be whoever was
   asked.
7. **[T2] a-thousand-games [payoff]** — 1,000 small games, each with its own rules. One of them
   never finishes its move.
8. **[T3] make-them-wait** — A queue with room for a few items. To make someone wait, you just
   don't answer yet.
9. **[T3] two-walks-at-once** — You're given two walks that call a function for each leaf, and
   can't be paused. Do they meet the same leaves in the same order?
10. **[T3] crawl [core]** — Workers take jobs, and each job can create more. When is it
    over?

**Search for:** 04 check-then-act race · 05 `swap!`, compare-and-swap · 06 `spawn`, asynchronous
reply · 07 one process per entity · 08 bounded buffer, back pressure · 09 same-fringe problem,
coroutine · 10 termination detection

| | First instinct | What the test does |
|---|---|---|
| 04 | `get`, check, `set` | Lets two clients read before either writes ✔ |
| 05 | Compare and swap, and try again | Counts how often your function ran: 3 times for 2 changes ✔ |
| 06 | Work it out, then take the next question | Asks a quick question during the slow one ✔ |
| 07 | One loop over a table of games | Lets one of the games run forever ✔ |
| 08 | Answer "full", and let the client try again | Counts the messages while someone waits: 51 instead of 1 ✔ |
| 09 | Collect both into lists, and compare | Has two walks that never end, and differ at the third leaf ✔ |
| 10 | Finished means that the list is empty | Uses jobs that only end if three are worked on at once ✔ |

---

## Aspect 03 — Waiting for the Right Message

**SICP:** 3.4.1, 3.4.2
**Big idea:** A mailbox isn't a queue that you have to work through. You say what you're waiting
for, and everything else stays where it is.
**Why it matters:** That's what makes a conversation readable from top to bottom. It's also where
time enters, and with it answers that are late, endless or never come.
**Prerequisites:** Aspect 02.
**Vocabulary:** selective receive, `make_ref`, `after`, deadline, deadlock, clock.

1. **[T1] pick-what-you-need** — Two orders arrive in parts, mixed and in any sequence. Put one of
   them together without storing anything yourself.
2. **[T1] newest-only** — A slow display gets 100 temperatures a second. Show the newest one
   that's there *now*, without waiting for another.
3. **[T1] whose-answer** — Two questions, two answers, and both answers look alike. Fill in what
   makes them different.
4. **[T2] all-at-once** — Ask ten processes, and return the answers in the order of the questions.
5. **[T2] late-answer** — You gave up waiting. Then the answer comes, just when you've asked
   something else.
6. **[T2] clock [core]** — Write a clock: a process that others ask to be woken
   up. Then a test can send an hour.
7. **[T2] whole-deadline [payoff]** — Read a request within 10 seconds. Explains Slowloris, an
   attack that blocks web servers by sending one byte at a time. *Uses 06.*
8. **[T3] urgent-first** — Stop now, even if 10,000 jobs came first.
9. **[T3] two-transfers-meet [contrast]** — Alice pays Bob while Bob pays Alice (SICP 3.4.2).
10. **[T3] conversation [core] [payoff]** — The relay's greeting: name, question, answer, welcome.
    One process for each client, and the code reads like the script. *Uses 01/10.*

**Search for:** 04 parallel map · 05 `make_ref`, `demonitor` with `flush` · 06 virtual time, fake
clock · 07 Slowloris, deadline propagation · 08 priority queue, `after 0` · 09 dining
philosophers, two-phase commit · 10 process per connection

| | First instinct | What the test does |
|---|---|---|
| 04 | Ask one after the other | Uses questions that wait for each other ✔ |
| 05 | Take the next answer that comes | Lets the old answer arrive first ✔ |
| 06 | `sleep`, and the real clock | Asks what happens after an hour, with a limit of a few seconds ✔ |
| 07 | A timeout for each read | Sends a byte just before each timeout ✔ |
| 08 | Take messages in order | Sends `stop` behind 10,000 jobs: all of them still run ✔ |
| 09 | Each account calls the other | Starts both at the same moment ✔ |
| 10 | One loop with a table of clients and their states | Lets one client's answer depend on a slow helper ✔ |

---

## Aspect 04 — Let It Crash

**SICP:** none
**Big idea:** If something impossible happened, you don't know what else is wrong. So don't go on.
Die, and let someone decide who still has a clean state.
**Why it matters:** This is what Erlang is known for, and it's hard to believe until you've seen
it work.
**Prerequisites:** Aspects 01–03.
**Vocabulary:** exit reason, `monitor`, `'DOWN'`, `link`, exit signal, `trap_exit`, `kill`, `try`,
orphan, stack trace.

1. **[T1] cause-of-death** — Five processes end, or don't. Say how: done, crashed, killed, already
   gone, or still at work.
2. **[T1] dominoes** — Ten processes. If any one of them dies, all must. Link as few pairs as you
   can. One of them ends normally, and the others live on. Why?
3. **[T1] last-words** — Run a function in its own process, and get its result without sending a
   message.
4. **[T2] clean-state** — A server was told something odd. It only notices later, and then every
   time. Write a keeper that starts a new one.
5. **[T2] lock-holder-dies [payoff]** — A lock that frees itself when its holder is gone, for
   whatever reason.
6. **[T2] stop-anything [payoff]** — Run a function for at most 50 milliseconds, whatever it does.
7. **[T2] everyone-goes** — Ten processes work on parts of one answer. If one fails, or if the
   caller dies, nobody keeps working.
8. **[T3] first-good-answer** — Ask three mirrors. One crashes, one hangs, and one is slow.
9. **[T3] same-bug [core]** — 1,000 crash reports came in overnight. Sort them into the bugs that
   caused them, with what the stack traces have in common.
10. **[T3] cage [core] [payoff]** — Run anything with limits on time and memory, and say how it
    ended. Leave nothing behind, including what it started itself. *Uses 06.*

**Search for:** 04 fail fast, `trap_exit` · 05 `monitor`, lease · 06 `exit(Pid, kill)` · 07 linked
processes, structured concurrency · 08 hedged requests · 09 error grouping, stack trace
fingerprint · 10 `max_heap_size`, group leader

| | First instinct | What the test does |
|---|---|---|
| 04 | Catch the error, and carry on | Asks again, after the cause is long gone ✔ |
| 05 | Unlock in `after`, which is Erlang's `finally` | Kills the holder ✔ |
| 06 | Stop waiting, and leave it running | Looks whether it's still there ✔ |
| 07 | Collect the results, and return an error | Looks for the other nine ✔ |
| 08 | Try one after the other | Puts the one that hangs first ✔ |
| 09 | Compare the error messages | Has one bug with many messages, and two bugs with the same one ✔ |
| 10 | Kill the process that runs too long | Looks for its grandchildren ✔ |

---

## Aspect 05 — Write the Hard Part Once

**SICP:** 1.3, 2.4.3, 3.1.1
**Big idea:** Split every server in two. One half knows about processes, messages and failure, and
is written once. The other is plain functions from a state to a state.
**Why it matters:** Your program's own logic no longer contains any concurrency, so you can test
it without any. And what you add to the general half, every server gets.
**Prerequisites:** Aspects 01–04.
**Vocabulary:** behaviour, callback, `gen_server`, `call`, `cast`, `gen_statem`, `postpone`.

1. **[T1] ticket-machine** — The loop is given. Write the two functions that make it a machine
   which gives out each number once, and returned ones first.
2. **[T1] wrap-anything** — A function that takes the callbacks of *any* server, and gives back a
   server that also counts its calls.
3. **[T1] leaderboard** — A real `gen_server` with two small bugs. One call hangs for five seconds,
   and the other one kills the server, because it asks itself.
4. **[T2] death-notice** — Write `call`, which asks and waits. If the server dies meanwhile, the
   caller must know at once.
5. **[T2] back-to-before [payoff]** — If a callback crashes, the server goes on with the state
   from before, and only the caller gets the error. All servers that you've written can do this
   now. *When is that safe, after all that aspect 04 said?*
6. **[T2] swap-the-rules [payoff]** — Give a running server other callbacks. It keeps its state.
7. **[T2] not-now [payoff]** — A door with states, and events that come too early. Put them off
   until they make sense.
8. **[T3] luck [core] [contrast]** — Find a bug in a server that takes three calls to
   show, with random calls and without starting it. Run 17 must be the same today, tomorrow, and
   without the 16 before it.
9. **[T3] shrink [core]** — A run of 40 calls fails. Find the few that matter.
10. **[T3] relay [core]** — The server for the conversation in 03/10, over TCP. Explains why
    `binary_to_term`, the easy way to turn bytes into values, isn't for bytes from strangers.
    *Uses 03/10.*

**Search for:** 04 `monitor` and `demonitor` · 05 `try ... of ... catch` · 06 `sys:replace_state`,
decorator · 07 `gen_statem` postpone · 08 stateful property-based testing · 09 delta debugging ·
10 `gen_tcp`, `{active, once}`

| | First instinct | What the test does |
|---|---|---|
| 04 | A timeout of a second or five | Kills the server, and measures how long the caller waits ✔ |
| 05 | `try` in each callback | Brings its own callbacks, without any ✔ |
| 06 | Stop the old one, and start a new one with its state | Asks through the old one's address, which others still have ✔ |
| 07 | Flags, and a buffer for early data | Sends data, login, data, and the greeting last ✔ |
| 08 | Seed the generator once, at the start | Asks for run 17 alone ✔ |
| 09 | Drop calls as long as anything still fails | Checks that it's still the same failure ✔ |
| 10 | One loop for all connections, with a buffer for each | Has one client whose command crashes, and one whose command never ends ✔ |

---

## Aspect 06 — Programs That Repair Themselves

**SICP:** none
**Big idea:** Decide in advance who restarts whom, and what may be lost. Recovery is the shape of
the program, not code inside the parts that fail.
**Why it matters:** It answers the objection to aspect 04: "but then it's dead". It also makes you
say which part of your state is precious.
**Prerequisites:** Aspects 01–05.
**Vocabulary:** supervisor, child specification, `one_for_one`, `rest_for_one`, `one_for_all`,
intensity, permanent, transient, temporary, error kernel.

1. **[T1] who-starts-first** — Three processes need each other at the start. Fill in the tree, so
   that it starts, and stops in the right order too.
2. **[T1] who-goes-with-whom** — Three systems and one kill each. Choose the strategy, by what
   must be left standing.
3. **[T1] is-this-normal** — A web server, a backup that runs once, and a guess that may fail.
   Which ones come back, and after what?
4. **[T2] your-own-supervisor** — Write a small one, on top of links. *Uses 03/06.*
5. **[T2] stale-partner** — A knows B. B dies and comes back, and A still talks to the dead one.
6. **[T2] know-when-to-quit** — If it dies again at once, a restart isn't the answer. Give up, and
   let someone higher up decide.
7. **[T2] survivors [payoff]** — A counter that may crash at any time, and a count that may not
   get lost. Put them in different processes.
8. **[T3] poison-job** — One of 100 jobs kills every worker that touches it. *Uses 04/10.*
9. **[T3] journal [core]** — Keep the state in a file, as a log. The power may fail in the
   middle of any byte. *Goes on from 01/09–10.*
10. **[T3] monkey [core] [payoff] [contrast]** — It kills each process of a system once, at each
    step, and checks what the system promised. Which of six systems break their promise? *Uses
    04/10.*

**Search for:** 04 `process_flag(trap_exit, true)` · 05 `rest_for_one` · 06 restart intensity · 07
error kernel · 08 poison message, dead letter queue · 09 write-ahead log, CRC, torn write · 10
chaos engineering, crash consistency

| | First instinct | What the test does |
|---|---|---|
| 04 | The worker catches its own errors and starts over | Kills the worker ✔ |
| 05 | Restart only what died | Asks A, after B came back ✔ |
| 06 | Restart forever, with a pause | Starts a child that can never work. Who finds out? ✔ |
| 07 | Save the state on the way out | Kills it, so there's no way out ✔ |
| 08 | Put the job back in the queue, and try again | Has one that never works. Does the run ever end? ✔ |
| 09 | Write the whole state to the file each time | Cuts the file after every possible byte ✔ |
| 10 | Kill a worker, and see that it comes back | Has a system that only breaks if the right process dies between two steps ✔ |

---

## Aspect 07 — Never Stop the System

**SICP:** none
**Big idea:** A system that runs for years gets too much work, hides its problems, and needs
changes. It can't stop for any of that.
**Why it matters:** A design that's right on paper can still fail here. And most platforms give
you little help with any of it.
**Prerequisites:** Aspects 01–06.
**Vocabulary:** back pressure, load shedding, `process_info`, reductions, trace session, old and
current code.

1. **[T1] the-lost-order** — Order 4711 is somewhere among 200 running processes, and none of them
   answers questions. Find it.
2. **[T1] who-did-it** — Something sets a price to 0 about once a minute. Three modules could.
   Find out which one, without changing them.
3. **[T1] stuck-in-the-past** — New code is loaded, and one of three loops keeps using the old
   one. At the next load, it dies. Change one word.
4. **[T2] too-much-work** — 50,000 jobs at once, and a slow worker. Nobody's mailbox may get long.
5. **[T2] say-no-early [payoff]** — For a while, twice as much work arrives as you can do. What do
   you answer first when it's over? *Uses 03/06.*
6. **[T2] find-the-sick-one [payoff]** — A system with 1,000 processes, which you can't change.
   One leaks, one is stuck, and two wait for each other.
7. **[T2] change-the-engine [payoff]** — Give running servers a new version whose state has
   another shape. Nobody gets disconnected.
8. **[T3] watch-from-outside** — What did this request cause? Find out which functions it reached,
   without changing the program, for two requests at the same time.
9. **[T3] crew [core]** — Workers that fetch their jobs. Some jobs never end, and some kill the
   worker. *Uses 02/10, 04/10.*
10. **[T3] recorder [core]** — Record what a server is told. After a crash, play it back
    without the server, and shrink it to the few messages that matter. *Uses 01/09, 05/08–09.*

**Search for:** 04 pull instead of push · 05 load shedding, CoDel · 06 `process_info`,
`current_stacktrace`, wait-for graph · 07 `code_change`, `sys:suspend` · 08 `trace:session_create`
· 09 work stealing, `simple_one_for_one` · 10 deterministic replay

| | First instinct | What the test does |
|---|---|---|
| 04 | Send the worker its jobs | Looks at the longest mailbox: 49,902 ✔ |
| 05 | First come, first served | Counts the answers that arrive in time after the rush: 0 of 300 ✔ |
| 06 | Ping everyone, and see who doesn't answer | Has one that answers, and leaks. And who waits for whom? ✔ |
| 07 | Start the new version with the old state | Has someone who's still connected to the old one ✔ |
| 08 | The coverage tool, which counts for all processes together | Runs two requests at once, and wants them apart ✔ |
| 09 | Hand out the jobs in turns | Has one job that never ends. What about those behind it? ✔ |
| 10 | Keep the last few log lines | Asks for the shortest way to repeat the crash ✔ |

---

## Aspect 08 — More Than One Machine

**SICP:** 3.4.2 (its last part, "Concurrency, time, and communication")
**Big idea:** From here, a slow machine and a dead one look the same. Every design for several
machines starts from that.
**Why it matters:** The code hardly changes, since processes were never allowed to share anything.
What changes is what you can *know*.
**Prerequisites:** Aspects 01–07.
**Vocabulary:** node, `noconnection`, at most once, at least once, idempotent, epoch, split,
merge.

1. **[T1] go-to-the-data** — Three nodes, and a large file on each. Count the words without moving
   a file. Mind what's evaluated where.
2. **[T1] slow-or-dead** — Cut a connection, then stop a machine. Say truthfully what you know:
   alive, dead, or can't tell. ✔
3. **[T1] only-one** — Two nodes start the same service at the same moment. One may win. Fill in
   how the other finds out.
4. **[T2] once [core]** — You sent a payment, and no answer came. Do you send it again?
5. **[T2] bad-line** — Messages get lost, doubled and mixed up. Deliver each one once, in order.
6. **[T2] epoch [core]** — The boss is silent, so a new one takes over. Then the old one
   wakes up.
7. **[T2] apart-and-together [payoff] [contrast]** — Two halves of a network count visitors on
   their own, and meet again. Nobody may be counted twice or forgotten.
8. **[T3] two-of-three [core]** — A value with three copies. Any one machine may be gone, and it
   needn't be the same one tomorrow. Nobody may ever read an old value after a new one was
   confirmed.
9. **[T3] bad-network [core]** — Five nodes and a network, all in one process, with repeatable
   luck. Find the delays and splits that break three well-known mistakes. *Uses 05/08–09.*
10. **[T3] spare-machine [core]** — A chat's log is kept on a second machine, which takes over.
    Your own bad network tests it. *Uses 08/09.*

**Search for:** 04 idempotency key · 05 sliding window, acknowledgment · 06 fencing token · 07
CRDT, grow-only counter · 08 quorum · 09 network partition, Jepsen · 10 log shipping, synchronous
replication

| | First instinct | What the test does |
|---|---|---|
| 04 | Send it again until an answer comes | Loses the answer, not the payment: paid twice ✔ |
| 05 | Assume that what's sent arrives, in order | Drops, doubles and reorders messages ✔ |
| 06 | If there's no heartbeat, take over | Brings the old one back, with a write that it's had all along ✔ |
| 07 | Add up both counts | Lets them meet twice ✔ |
| 08 | Write to all copies that answer, and read from the first | Brings a copy back that missed the last write ✔ |
| 09 | A few tests, in which the network works | Has a mistake that needs one lost copy at the wrong moment ✔ |
| 10 | Copy the state every second | Stops the first machine right after it said "done" ✔ |

---

## Capstone: Carry On (a sketch)

It gets its own `CAPSTONE.md` before it's built.

The student writes an engine for programs that must finish, and the cluster that it runs on. Such
a program is an ordinary function:

```erlang
trip(Who) ->
    attempt(fun() ->
        [Seat, Room] = all([
            fun() -> step({seat, Who}) end,
            fun() -> first([fun() -> step({room, north, Who}) end,
                            fun() -> step({room, south, Who}) end]) end]),
        step({charge, Who}),
        case wait_for(confirm, days(3)) of
            confirm -> step({ticket, Who}), {travels, Seat, Room};
            timeout -> give_up(never_confirmed)
        end
    end, fun(Why) -> {canceled, Why} end).
```

It asks the airline and two hotels at the same time, and takes the hotel that answers first. It
waits for three days. **Whatever happens to the machines meanwhile, in the end Ann has one seat,
one room, one ticket and one bill, or nothing at all.** Nothing in the function says how. In the
languages you know, this is a table of states, a queue, a scheduler, and code that compares them
after a crash.

**Where the puzzle is.** Writing down each answer and running the function again from the top is
the easy part, and it's milestone 1. Then the questions start:

- The machine died after asking the hotel, and before it wrote that down. Was the room booked?
  Nobody knows, and it has to be canceled anyway.
- The request to cancel overtakes the request to book.
- Two things run at the same time. Which one is "step 3" when the function runs again?
- A program that pays the rent every month never ends, and its log never stops growing. Cut it
  off, and the first step of this month looks like the first step of last month.
- A machine is replaced. Its copies go to another one, and the program must not stop, although its
  owner can die in the middle of the move.

### Twelve milestones in four parts

The other capstones have eight. Each part ends with something that works and can be shown.

| | # | What must hold | Starts from |
|---|---|---|---|
| **One machine** | 1 | After a crash, the program carries on, and no finished step is done again | 01/09, 06/09 |
| | 2 | The crash comes between doing a step and writing it down. Ann pays once | 08/04 |
| | 3 | It waits for three days, or for a message. What was confirmed once is never forgotten | 03/06, 05/10 |
| **Richer programs** | 4 | Several steps at the same time, and the log still fits when they finish in another order | 03/04, 04/07 |
| | 5 | The first one wins. If a program changes its mind, everything that it began is undone, also what nobody is sure about | 04/08, 06/08 |
| | 6 | Programs that never end, with a log that doesn't grow | 06/09 |
| **Many machines** | 7 | Any machine may die, or only be slow and come back believing that it's still in charge | 08/06, 08/08, 08/10 |
| | 8 | Five machines. One is taken away for good, another one is new, and its programs move while they run | 08/08, 07/07 |
| | 9 | 10,000 programs, more work than the machines can do, and steps that hang or eat all memory. Nobody waits for somebody else's broken step | 04/10, 07/04–05, 07/09 |
| **Never stop** | 10 | A simulated world that finds the smallest set of faults that breaks an engine. Seven broken engines are given, and the student's own must survive | 05/08–09, 06/10, 08/09 |
| | 11 | 300 programs hit the same bug. They wait, somebody loads the repaired code, and they carry on from that line. If the new code doesn't fit an old log, the program says so | 04/09, 07/06–07 |
| | 12 | All of it at once on five real nodes: customers on TCP, a new version, a machine replaced, and the plug pulled. At the end, the books balance | 05/10, 07/10, 08/10 |

**Why it's the capstone for this language.** High availability is what Erlang was made for, and
here it's the whole task. Each process already gets everything through messages, so there's one
place to record them, and one place to break them. Thousands of programs can wait for days, a
process each. And milestone 10 controls *real* processes: it lets them run until all of them wait,
and then does exactly one thing. Threads that share memory can't be held still like that.

### What was tried

`prototype/storm.erl` is an engine with milestones 1 to 8, in about 130 lines without comments,
and the simulated world of milestone 10. ✔

- **It works.** 320,000 random plans, each with up to 16 faults: machines that die, two owners at
  once, lost, late and doubled messages, a clock that jumps, and copies that move. No promise was
  broken.
- **The world finds mistakes, but not all.** I planted eight that a student might make. Seven were
  found within 1,000 plans, and shrunk to five faults or fewer. The eighth wasn't found in 24,000:
  an owner that takes over the longest log, and not the one from the newest epoch. I don't know
  whether the faults are too tame, or whether it does no harm in this design. Find out before
  building milestone 7.
- **It found one of mine.** In my first version, a machine whose copies had moved away answered
  with an empty log, and the next owner started the trip again. It took a move, a second owner and
  a confirmation at the right moment. I wouldn't have thought of testing that.
- **The same plan gives the same run:** 300 plans, 5 times each, without a difference. That needs
  a single scheduler (`erl +S 1`). With four, 122 of the 300 differed.

`prototype/carry.erl` is the smaller engine from the first draft, on three real nodes. It also
shows that the two familiar designs fail: a status that's saved after each step does a step twice
in 87 of 484 runs, and taking over after a timeout gives two different endings in 22. ✔

**Not tried:** milestones 9, 11 and 12, a store for the list of who has which copies (the
simulation simply knows it), real splits between nodes, and all of it as exercises.

**What to measure first.** Cages get in each other's way. On a busy machine, one at a time took 0.7 ms, three at
once 4 ms each, and ten at once 19 ms each. ✔ Each cage asks every process for its group leader, and asks again
when any process has just ended. 10,000 programs with several steps each need something faster: perhaps a cage
that asks only new processes, or only cages for steps from strangers.

**What it can't do.** If the machine dies after charging and before writing that down, the next
one charges again. That's only safe if the bank recognizes the repeated request by its number. No
engine gets around this, and 08/04 is where the student finds out.

**This exists.** Temporal and Restate are products with this idea, and FoundationDB is known for
being tested in a simulation like milestone 10. Say so, and compare at the end. The point isn't to
compete with them, but that the student has every part of one in hand.

**Considered and dropped:**

| Idea | Why not |
|------|---------|
| A fuzzer that survives its targets | AFL is the standard. What counts there is speed, where Erlang is weak, and a worker that's lost costs nothing. What was good about it is now milestone 10, which changes *when things fail*, and not bytes. |
| A chat service on several machines | It's the closest to Erlang's history, but a lost message is easily forgiven, so there's less to prove. The relay in the exercises covers it. |
| A key-value store with Raft | That's a well-known course project in Go, and the algorithm would matter more than the language. |

---

## Rules for writing the exercises

These replace the Clojure-specific parts of `COURSE_AUTHORING_SPEC.md`.

**Toolchain.** Erlang/OTP 29.2.1, which ships with everything the module needs. No `rebar3` and no
packages. The container starts from the official image `erlang:29.2.1-slim` (457 MB). All checks
in `prototype/` pass in it, without a network and as an ordinary user. ✔ Erlang needs a home
folder that it can write to, or several nodes don't start. ✔

**Layout.** Everything is in the exercise's folder, without links: `PROBLEM.md`, `starter.erl`,
`test.erl`, and in `.solutions/` the files `solution.erl`, `after.md` and, from 04 on,
`old-way.erl`. The module's name is the folder's: `04-nobody-planned-for-this` has
`-module(nobody_planned_for_this)`. So names must be unique in the whole course. An exercise uses
an earlier one simply by calling its module, and the kit loads it. Don't choose names for
functions that the shell already has, such as `h`, `f` or `q`.

**Blanks.** Use `?___`. To plain Erlang, that's an undefined macro, and so an error in any place.
✔ The kit turns a clause with a blank into one that says so when it's reached, and drops the
clauses below it. So the student can fill in one clause after the other. Don't use `___` as in the
other modules: in a pattern, it's a variable that matches anything, and the file compiles. ✔ An
exported function that isn't there counts as "not written yet". The starters of T3 use that.

**Tests.** `test.erl` has a function `questions()`, which returns a list of `{Label, fun() -> ...
end, Expected}`. The student sees what's between `fun() ->` and `end`, as you wrote it, so write
it as one would type it in `./ask`. `Expected` is a value, or `crash`, or `{crash, Term}` for a
crash whose message shows that term. A blank or a missing function never counts as a crash. Any
other function in `test.erl` is a helper that the student doesn't see, so give it a name that says
what it does.

**Tools for tests.** `course/lab.erl` has what most tests need: `at_once`, `rush` (all the first
messages are there before any is answered), `frozen`, gates, `within`, `gone`, `received` (counts
messages), `calm` (returns when nobody moves any more), and `machines`, which starts more nodes in 0.2
seconds, with `cut`, `heal` and `unplug` for what happens to them. Import them in `test.erl`. They
work in `./ask` too, and so do the test's own helpers, so that a student can type a question as it's
shown.

**Limits.** The kit runs each question in its own process, and kills it after 5 seconds. That
works for endless loops, and for processes that ignore exit signals. ✔ Each process has a limit of
256 MB, also those that the student's code starts. ✔ After each question, the kit kills everything
that was started for it. It finds them with its own trace session, which doesn't disturb the
student's tracing. An endless recursion that only fills the stack is often slow enough to reach
the time limit first. ✔

**No real time in tests.** In one test, bytes arrived every 20 milliseconds, with a deadline of
100 milliseconds. On a busy machine the bytes were sometimes late, and then the old way passed: in
3 of 48 runs. ✔ The other 25 pairs never failed. Whatever is about time takes a clock (03/06), and
the test moves it. Until then, a test may wait for something, but never conclude anything from
*how long* it took, unless the difference is a second or more. The same mistake made the
capstone's prototype hang, until time only passed when somebody was waiting for it. ✔

**Don't wait once per item.** Two tests called `wait_until` 500 times in a row, and failed in 7 of 20 runs on a
busy machine. ✔ Start everything, and call `calm` once. The gates run each solution once and don't see this, so
repeat each solution 20 times while other programs keep all cores busy.

**Make the worst moment happen, don't wait for it.** 1,000 clients may or may not hit a race. Two
tools hit it every time. ✔ Put a process in between, which holds back the first messages until all
of them are there. Or stop a process with `erlang:suspend_process`, fill its mailbox, and let it
go. For the first one to work, an answer must be recognized by its reference, and never by the pid
of whoever was asked.

**Choose the better exercise, not the one about security.** Security is welcome as a setting where
it fits, and never a reason to prefer an exercise.

**Make the old way fail.** As in Prolog: each T2 and T3 exercise has an `old-way.erl`, in the best
style that the student already knows. It must answer the ordinary question, and fail another. Look
at *how* it fails, too. "False" isn't enough to see that it failed for the intended reason.

**Say it afterward.** The explanation is in the exercise's `.solutions/after.md`, and `./check`
shows it when everything passes. So `PROBLEM.md` has no section that gives away the point. Name a
failing test after what happened ("The holder was killed. Who gets the lock?").

**Blanks need thought.** If the comment beside a blank says what goes in, it isn't a puzzle. Say
what the program must do, and let the test show what it does instead.

**The cage isn't a prison.** It protects against bugs. Code that wants to can kill any process,
and a program that creates a million atoms ends the whole system. ✔ Say so in 04/10 and the
capstone.

**Runs that repeat.** If a test needs the same run twice, let one process decide everything that
moves, and act only when all others wait. Find the others by tracing (`procs` and `set_on_spawn`),
since asking for all processes takes 0.7 milliseconds each time. Start Erlang with `+S 1`. ✔

**Tracing.** Load a module before you trace it. Otherwise there's no error, and no trace either. ✔

**Several nodes.** Start them with `peer`, and `connection => standard_io`. Otherwise a test that
cuts the connection also stops the other node. ✔ If one connection is lost, Erlang's `global` cuts
others by itself. To test a split, turn that off with `prevent_overlapping_partitions`. ✔

**Avoid what's new or old.** `catch` without `try` is deprecated since OTP 29, and gives a
warning. ✔ Native records are still experimental. Use maps and tuples.

---

## Left out on purpose

Types with Dialyzer, applications and releases, `rebar3`, ETS beyond what 01/06 warns about,
Mnesia, code in C, and web frameworks. The module README should list them under "Where to go
next", together with Elixir, and with Akka and Orleans, which brought some of these ideas to the
JVM and .NET.
