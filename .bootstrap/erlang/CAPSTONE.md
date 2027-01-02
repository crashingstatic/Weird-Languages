# Erlang Capstone: Carry On

**Status: a plan. Nothing is built yet, and the human checks it first.** ✔ marks what was tried, with the
prototypes in `prototype/`.

The student writes an engine for programs that must finish, and the cluster that it runs on. Such a program is an
ordinary function:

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

It asks the airline and two hotels at the same time, and takes the hotel that answers first. Then it waits for three
days. **Whatever happens to the machines meanwhile, in the end Ann has one seat, one room, one ticket and one bill,
or nothing at all.** Nothing in the function says how.

## Why this capstone

**High availability is what Erlang was made for,** and here it's the whole task. In the languages that the student
knows, this function is a table of states, a queue, a scheduler, and code that compares them after a crash. Here it
stays a function, because a process can wait for three days, and because everything that it learns about the world
comes in a message. So there's one place to write things down, and one place to break them.

**The familiar designs fail.** ✔ A status that's saved after each step does a step twice in 87 of 484 runs. Taking over
after a timeout gives two different endings in 22.

**It needs every aspect:**

| Aspect | What it contributes |
|--------|---------------------|
| 01 Say what you expect | The state is what the log makes of it (01/09). A log that doesn't fit stops the program |
| 02 Processes that remember | One process owns one log |
| 03 The right message | Answers with a reference, waiting with a deadline, everything at the same time (03/04, 03/06) |
| 04 Let it crash | A program can be killed at any moment. Cages for steps (04/08, 04/10) |
| 05 The hard part once | `{State, Handle}` for the disks, random plans, shorter failures, the relay (05/08 to 05/10) |
| 06 Repair themselves | The journal, and restarts that don't make it worse (06/04, 06/09, 06/10) |
| 07 Never stop | Too much work, and new code under running programs (07/03 to 07/08) |
| 08 More than one machine | Once, epochs, two of three, merging, bad networks (08/04 to 08/10) |

**It isn't an exercise with one right design.** Temporal and Restate are products with this idea, and FoundationDB is
known for being tested in a simulation like milestone 10. The README says so, and compares at the end.

## One engine that grows

The other capstones have a file per milestone. Here, all milestones work on the same few files, and **a milestone may
break an earlier decision**. In milestone 1, "the third step" is a good name for a step. In milestone 4 it isn't. That's
how such programs are really written, so `./check capstone` always runs all tests so far.

| File | What it does | Milestones |
|------|--------------|------------|
| `program.erl` | What programs call: `step`, `all`, `first`, `attempt`, `give_up`, `wait_for`, `again` | 1 to 6, 11 |
| `owner.erl` | The process that owns the log of one program | 1 to 6, 11 |
| `copies.erl` | A log on three machines | 7, 8 |
| `hands.erl` | Does the steps, with limits | 9 |
| `storm.erl` | A simulated world that breaks an engine in the same way again | 10 |
| `machine.erl` | One machine of the cluster | 11, 12 |

Students may add files. Only the functions below are fixed.

### The world

Everything that the engine wants from outside goes through one process, the *world*. It's fixed, so that a test, the
student's own storm, and five real machines can take its place. ✔ The same engine ran in a simulated world and on real
machines, without a change.

```erlang
World ! {ask, {Machine, self()}, Ref, Whom, Question}      % the answer is {Ref, Answer}, or {Ref, no_answer}
```

| Whom | Questions |
|------|-----------|
| `{service, Name}` | `{do, Key, What}`. The same key gets the same answer again, and nothing is done twice. `{undo, Key}` is `ok`, also for a key that the service hasn't seen. Then it refuses the `do` when it comes |
| `{disk, Machine}` | `{read, Id}` and `{add, Id, Entry}` in parts 1 and 2. From milestone 7 on, the student decides |
| `clock` | `now`, and `{wake_at, Time}` |

`no_answer` means that nobody knows. The first element of a step is the name of its service.

## The twelve milestones

Each part ends with something that works and can be shown.

### Part one: one machine

`owner:start(World, Machine, Id, {Module, Function, Args})` starts a program, or carries on with it. Programs are
named like this, and not given as funs, because milestone 11 needs it.

**1. Carry on.** After a crash, the program goes on, and no finished step is asked for again. *Uses 01/09, 06/09.*
The test kills the owner at each message, one run for each, as in 06/10.
*Mistakes:* finds an old answer by what was asked, so a program that asks twice for the same thing gets one · writes
the log only at the end.

**2. Nobody knows.** The machine died after asking, and before writing down the answer. *Uses 08/04.* The idea to find:
the key has to be the same after a crash, and different for every step and every program.
*Mistakes:* a new reference as the key · the question as the key · gives up at `no_answer`.

**3. Three days.** `wait_for(What, Ms)`. *Uses 03/06.* Messages arrive before anybody waits for them, twice, or while
the machine is off. What was confirmed to the sender is never forgotten. ✔
*Mistakes:* says "got it" before it's written down · writes down how long to wait, and not until when · takes the same
message twice · decides again when it starts again, and now it's a timeout.

### Part two: richer programs

**4. At the same time.** `all(Funs)`. *Uses 03/04.* The log still fits when the steps finish in another order. Which one
is "step 3" now? ✔
*Mistakes:* counts steps in the order in which they begin · runs them one after the other.

**5. Change your mind.** `first(Funs)`, `attempt(Fun, Else)`, `give_up(Why)`. *Uses 04/08, 06/08.* Everything that was
begun is undone, the newest first, and also what nobody is sure about. ✔
*Mistakes:* writes a step down only when it's done, so it doesn't know what to undo · undoes the losers before the winner
is written down · undoes only what it has an answer for.

**6. Forever.** `again(Arg)` starts over and forgets the log. *Uses 06/09.* A program that pays the rent every month has a
log that doesn't grow. ✔
*Mistakes:* this month's first step has the same key as last month's, so the rent is paid once · forgets messages that
nobody has waited for yet · uses an old message again.

### Part three: many machines

**7. Any machine may die.** Or it's only cut off, and comes back believing that it's still in charge. *Uses 08/06, 08/08,
08/10.*

```erlang
copies:disk()                                 % {State, Handle}: what one machine keeps
copies:open(World, Machine, Id, Group)        % {Entries, Copies}. A group is {Number, [M1, M2, M3]}
copies:add(Entry, Copies)                     % Copies, once it's safe. It ends the caller if somebody else took over
```

The promise is about the log alone: **what was confirmed is in every later owner's log.** The test has owners that each
write something different. See "What trying it showed" for why.
*Mistakes:* everyone may write · two owners on the same machine have the same epoch · takes the longest log, and not the
one from the latest owner. ✔

**8. Take a machine away.** `copies:move(NewMachines, Copies)`. *Uses 08/07, 08/08.* One of five machines is gone for good,
and another one is new. The copies move while the program runs, and the owner can die in the middle of it. Who knows
where the copies are now, if somebody was away the whole time?
*Mistakes:* says where the copies went before they're there · an old machine answers with an empty log instead of a note ·
follows a note that only one machine has · an owner gets a new epoch by moving, although it has been replaced · the note
loses against an older log, because an atom is smaller than a tuple. ✔

**9. Too much at once.** `hands:start(Services, Limits)`, and the disk in a file. *Uses 04/10, 06/09, 07/04 to 07/08.*
10,000 programs, and services that hang, crash or eat all memory. Nobody waits for somebody else's broken step.
Two things are right and much too slow, and the student has to find out which:
- *The cage.* The one from 04/10 looks at every process of the system. ✔
- *The disk.* One `datasync` for each entry, although 50 others are waiting in the mailbox. ✔ The test counts them.

*Mistakes:* one limit for all services, so a service that hangs uses all of it · tries a broken step again at once, forever.

### Part four: never stop

**10. The storm.** *Uses 05/08, 05/09, 08/09.* A simulated world that finds the faults that break an engine, and tells a
short story about them.

```erlang
storm:play(System, Faults)       % holds, or {broken, Story}. The same faults always give the same story
storm:find(System, Runs)         % holds, or {broken, Faults}, each of which is necessary
```

It controls *real* processes: it lets them run until all of them wait, and then does exactly one thing. Threads that
share memory can't be held still like that. The test gives it twelve systems, and eleven are broken: ten
engines, and a service that forgets what was undone. Three of them are only found by good plans. Then it's the turn of the student's own engine.
*Mistakes:* lets two things happen at once · never kills anybody while a write is on its way · shortens the faults until
it's another bug · says that the right one is broken.

**11. New code.** *Uses 04/09, 07/03, 07/06, 07/07.* 300 programs hit the same bug. That's one report, and not 300. They wait,
somebody loads the repaired code, and they carry on from that line. If the new code doesn't fit an old log, the program
says at which step, and does nothing. ✔
*Mistakes:* gives the old answer to a new question · doesn't notice that the new code never asked for something in the
log · loads code twice, which kills everyone who still waits in the old one.

**12. Everything at once.** *Uses 05/10, 07/10.* Five real machines, customers on TCP with the relay from 05/10, 200 trips, a
new version, a machine replaced, and the plug pulled. At the end, the books balance. ✔ without TCP and the new version.
*Mistakes:* copies the list of addresses when a program starts, and never finds the new machine · the new machine isn't
told about moves that began before it came. ✔ Both happened to me. The programs just stood still.

## What trying it showed

`prototype/storm.erl` has milestones 1 to 8 and 10 in one file, `many.erl` has parts of 9 and 11, and `real.erl` runs the
engine from `storm.erl` on real machines.

**The engine keeps its promises** in 60,000 random plans for the log alone, and 40,000 for the trip, each with a bad
network or several faults at once. ✔

**I broke it myself, three times,** while I replaced two simplifications of the first draft. The simulation found all
three. They are the last three mistakes of milestone 8. One of them needed 60,000 plans, until the plans got better. So
students will make them too, and the test has to find them.

**How to choose faults** decides whether the tests are worth anything. ✔ Three changes made the difference:

| Change | What it did |
|--------|-------------|
| Test the log's own promise, with owners that write different things | Wrong logs rarely hurt a trip, because a step that's asked for again gets the same answer. "Takes the longest log" was never found with trips, in 56,000 plans |
| Each plan has few kinds of faults, and more of each | The same mistake: 3 of 15,000 plans, and not 1 of 12,000. *Search for: swarm testing* |
| A network that's bad all the time, in two of three plans, and otherwise only faults of machines and the network | 1 of 1,000. And the rarest mistake, "follows a note that only one machine has", went from 1 of 60,000 to 1 of 2,000 |

The first plan that finds each mistake, and the shortest story from up to six such plans: ✔

| Mistake | Plan | Faults | Mistake | Plan | Faults |
|---------|------|--------|---------|------|--------|
| A step isn't written down before it's done | 1 | 0 | Says where the copies went too early | 29 | 2 |
| The same keys after starting over | 1 | 0 | A service forgets an undo | 158 | 3 |
| Everyone may write | 5 | 1 | A note that only one machine has | 1322 | 11 |
| Two owners with the same epoch | 10 | 4 | Takes the longest log | 1385 | 7 |
| "Got it" too early | 10 | 2 | A new epoch by moving | 2172 | 4 |
| An empty log instead of a note | 10 | 2 | | | |

5,000 plans find all of them, and take 6 to 8 seconds here. A single plan can leave a story with 78 faults, which helps
nobody. So shorten several, and take the best.

**The same plan gives the same run,** 5 times each for 300 plans. ✔ It takes a single scheduler, and
`erlang:system_flag(schedulers_online, 1)` is enough while the program runs. With four, 79 of 200 plans differed.

**Real machines work in a test.** ✔ 200 trips on five nodes, one machine replaced, another one killed: 134 confirmed, 66
canceled, no wrong bill, in 3 seconds. The same in 3 of 3 runs.

**What's slow:** ✔

| | One step | 10,000 programs, 3 steps each |
|---|---|---|
| The cage from 04/10 | 5 ms while 20,000 processes wait | 200 programs take 6.6 s |
| A cage that's told who was started, with a new trace session each time | 1.1 ms | 34 s |
| A worker that keeps its trace session | 0.009 ms | 0.46 s |
| `datasync` for each entry | | 3,000 for 1,000 programs |
| One `datasync` for everyone who waits | | about 130 for 10,000 programs, without cages |

The last cage left nobody behind in 1,000 steps that started 100 processes each.

**Not tried:** the disk in a file together with copies, TCP and a new version on real machines, limits for each service, and
all of it as exercises. I don't know how long a student needs for it.

## Tests

- **Parts one and two** kill the owner at each message, one run for each. Nothing is random.
- **Milestones 7 and 8** use the reference version of the storm, with 5,000 plans, and print the shortest story. So the
  student is judged by a tool that they only build in milestone 10. They see what it does, and not how.
- **Milestone 10** compiles the broken systems from the reference, with one line changed in each.
- **Milestone 12** uses `lab:machines`.

**If somebody is stuck:** `.solutions/` has the reference as it was after parts one, two and three. Copy one, and go on from
there.

**What the runner needs:** several files per milestone, all earlier tests again, 30 seconds for a question with random
plans, and the student's pieces from the aspects, or the reference versions with `--use-solutions`.

**Gates:** the reference passes all twelve tests. The version after part one passes 1 to 3 and fails 4, and so on. Each
planted mistake fails the test of its milestone. The two familiar designs fail 2 and 7. Everything passes 20 times on a
busy machine.

## What it can't do

If a service doesn't recognize a repeated request by its key, the engine can't help. Ann pays twice, or never. No engine
gets around this, and 08/04 is where the student found out. The README has to say it next to the first example.

It also trusts its machines. One that lies can break everything.

## Out of scope

Listed in the README as "Where to go next": reading a log without its owner, programs that start other programs, machines
that lie, and a log that's sent in pieces instead of as a whole.

## Considered and dropped

| Idea | Why not |
|------|---------|
| A fuzzer that survives its targets | AFL is the standard. What counts there is speed, where Erlang is weak, and a worker that's lost costs nothing. What was good about it is now milestone 10, which changes *when things fail*, and not bytes |
| A chat service on several machines | It's the closest to Erlang's history, but a lost message is easily forgiven, so there's less to prove. The relay in the exercises covers it |
| A key-value store with Raft | That's a well-known course project in Go, and the algorithm would matter more than the language |
| A central list of who has which copies | It would need copies itself. A note in the old place is enough, and machines tell each other the newest number they know |

## Building it

Part by part, in the order above: reference, tests, starters, planted mistakes, and the README's section. The runner
comes first. Each part is pushed when its gates pass.
