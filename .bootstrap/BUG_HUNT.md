# Bug Hunt

**Status: on hold. Don't build it yet.** The human has decided on the format, and wants to come back to this once
all languages have been fleshed out, with their capstones. Until then, this is a design with experiments, and
nothing is in front of students.

**Decided:**

- **One service for each language,** and not the same one everywhere. Each is the kind of program that the
  language is really used for.
- **All holes from the tables:** 9 for Clojure, 10 for Haskell, 9 for Prolog and 9 for Erlang.
- **Students find each hole, prove it, and repair it.**

Every language makes some mistakes impossible, and others easy. This is about the second kind: security holes
that a careful programmer puts into a Clojure, Haskell, Prolog or Erlang program *because* of what the
language is like. Injection into SQL, a missing check, or `../` in a path are in every language, so they
aren't in here.

## What a student does

They get a program of 150 to 250 lines, written the way people write in that language, and one page that says what
it does and what it promises. They're told how many holes there are. For each one:

1. **Find it.** Read the program. No hints about where, or which promise.
2. **Prove it.** Write the requests that break a promise, one per line, into `attacks/1.txt`. The checker plays
   them against the original service, and says which promise broke. It doesn't trust the service for that: it
   compares sums, documents, processes and the log itself.
3. **Repair it.** Change the service. The checker plays all attacks again, its own included, and a set of
   ordinary sessions, which must still work. So nobody can repair a hole by removing the feature.

The holes can be found in any order, and each counts on its own. This fits the rules of the course: it's a puzzle,
tests check behavior, and nobody searches the student's source. It's also what a researcher does: a finding
without a proof doesn't count.

**How does the checker know that two attacks use the same hole?** The reference has one small patch per hole. An
attack belongs to the hole whose patch stops it. If it takes two patches, the attack uses two holes, and the
checker says so and asks for a simpler one. The same patches prove that every hole is real, and that it can be
repaired alone.

**Some attacks need more than one client.** In the file, each line says who sends it, and `repeat 1000` plays the
lines again and again, with all clients at the same time:

```
ann    cd private/
ann2   get wages.txt
```

**Where it goes:** `languages/<language>/bug-hunt/`, next to the capstone, and after it. It's optional, and
nothing else depends on it. At the end, `after.md` goes through all holes, and asks one question: *which of these
could happen in the other languages that you know, and what would prevent it there?* It's also where the
comparison is made that used to be the reason for a common service.

## The four services

All holes in these tables were tried in the versions that the course uses: Clojure 1.12, GHC 9.10.3, SWI-Prolog
11.0.4 and OTP 29.2.1. Most were tried alone. **The services themselves exist only on paper.** The column "Where"
says which part of the service has the hole. Each one has to sit in a line that makes sense, and that works in
ordinary use.

### Clojure: the Reading Room

An archive. Members read and search documents, fetch files, order printed copies with their credits, and edit their
profile. Each request is a map, such as `{:do :read, :id 501}`. Everything is plain data: that's how Clojure
services are written.

**It promises:** (A) You only have the rights that somebody gave you. (B) Only those who may read a document see
it. (C) Each copy is printed once and paid for once, and no credits appear from nowhere. (D) No request runs code.
(E) Everybody gets an answer, whatever others send.

| Hole | What happens | Where | Breaks |
|------|--------------|-------|--------|
| `read-string` for a request | `#=(java.lang.System/getProperty "user.dir")` runs while it's being *read* | Reading a request | D |
| `(contains? readers id)`, and `readers` is a vector | It asks for an index. Member 0 is always in, and 501 never | Who may read | B |
| `(every? granted (:needs doc))` | `:needs` is missing or spelled differently, so it's `nil`. Every element of nothing is granted | Documents that need a clearance | B |
| `(binding [*member* ann] (filter visible? docs))` | The lazy list is looked at after `binding` is over, with somebody else's rights | Search | B |
| `swap!` with a function that sends the order to the printer | With 8 threads, the function ran 7000 to 8000 times for 4000 changes. Each repeat prints another copy | Ordering a copy | C |
| A macro that uses its argument twice | The argument has the current folder in it. The check sees `shelf/`, and the use gets `private/`, because the same member has changed it in a second connection. One try in five worked | Fetching a file | B |
| `{:pre [(pos? n)]}` as the check for a gift of credits | Gone if the program is compiled with `*assert*` off, as in production. Then `-5` is given | Giving credits away | C |
| `(try (map parse lines) (catch ...))` | The error comes later, outside of `try` | Ordering from a list | E |
| `(merge member changes)` | `{:role :admin}` comes in with the new address | Editing a profile | A |

### Haskell: the Clearing House

It moves money between banks. Orders are checked, can be changed, saved and loaded, and are paid in several
currencies. An audit log has each payment. The types look as if nothing could go wrong: that's why people choose
Haskell for this.

**It promises:** (A) No payment is below 1 or above the limit, and no money appears or vanishes. (B) Every payment is
in the audit log. (C) The next client is answered within a second, also after a year. (D) No password shows up in an
answer or in the log.

| Hole | What happens | Where | Breaks |
|------|--------------|-------|--------|
| `Payment (checked n) note` | Nobody looks at the amount before it's booked, so `checked` never runs. "paid" | Taking an order | A |
| `try (pure (read line))` | `try` sees no error, since nothing has been computed. It comes later, in another place | Reading a request | C |
| A derived `Read` for requests | Six pairs of parentheses take 0.2 s, and each pair makes it 7 to 8 times slower. 12 took more than 5 s | Reading a request | C |
| A module that hides the constructor, and exports the field | `order { amount = n }` changes a checked value, with no constructor in sight | Changing an order | A |
| `deriving Read` for a checked type | `read` makes one without the check | Loading saved orders | A |
| `fromIntegral` between number types | 4294967301 becomes 5, and 300 becomes 44. The check saw the large one | Sending an order to a bank | A |
| `read "NaN"` as an amount | `n > 100` is false, and so is `n <= 100`. In a `Map`, it can be stored and never found | Foreign currencies | A |
| `forkIO` for the log | An exception ends that thread only. The service goes on without a log | The audit log | B |
| `modifyIORef counter (+ 1)` for each request | 3 million requests later, 600 MB of sums that nobody has computed | Statistics | C |
| `deriving Show` for an account | The password is in the log | Logging a failed login | D |

### Prolog: the Booking Desk

Rooms, bookings, and hours that each group may still use. People ask questions with holes in them: which room is free
on Friday, who has booked the hall, which rooms have more than 20 seats. That's what Prolog is good at, so terms
with variables from a client are a feature here, and not a mistake in itself. Members can also save a search, and
post wishes for the schedule.

**It promises:** (A) You're only who you can prove to be, and only in the groups that you belong to. (B) A private
booking is only shown to those who take part. (C) Nobody books more hours than they have, and no hours get lost. (D)
No request runs code. (E) Whoever is blocked can do nothing.

| Hole | What happens | Where | Breaks |
|------|--------------|-------|--------|
| `account(Name, Password, _)` with terms from the client | `login root P`: a variable matches every password | Login | A |
| A cut that relies on an open answer | `rights(X, none) :- blocked(X), !.` is skipped if somebody asks `rights(root, all)` | Checking rights | E |
| A grammar that can go back | Somebody has 15 hours and books 50. 50 is too much, so it reads `5` and a comment. It says yes, and the hall is taken for a booking that nobody meant | Reading a booking | C |
| `retract`, and then something fails | Backtracking undoes everything, except this. Give hours to a group that doesn't exist, and they're gone | Passing hours on | C |
| A list of forbidden goals | The goal is put together later, from `sh` and `ell`. At the time of the check, it's a variable | Saved searches | D |
| `show Id` with a variable | The question has a hole where the service expected a number. It goes through all bookings until one fits | Showing a booking | B |
| `memberchk(admin, Groups)` with a list from outside | `[guest\|_]` has room for an admin. The check puts one in | The member's card | A |
| `Hours #> 0` as a check | No number, and still yes. Even `X #> Y, Y #> X` says yes | Booking "at least two hours" | C |
| `assertz` of a term from outside | It was supposed to be a fact, and is a rule | Wishes for the schedule | D |

### Erlang: the Switchboard

A telephone exchange. It puts calls through, charges them to a prepaid credit, lets supervisors listen in, and passes
on text messages. It asks a slow directory on another machine who somebody is. A call may crash, and the exchange
goes on: that's what Erlang was made for.

**It promises:** (A) You're only who you can prove to be. (B) Only those with a level of 5 or more can listen in. (C)
Nobody talks for more than their credit, and the sum of all credit stays the same. (D) No request runs code. (E) The
exchange goes on for everybody, whatever one client sends. (F) No password shows up in an answer or in the log.

| Hole | What happens | Where | Breaks |
|------|--------------|-------|--------|
| `Level >= 5`, and the level is missing | `undefined >= 5` is true. So is `"17" >= 18`. Every atom and every text is more than every number | Listening in | B |
| A guard that crashes | `when N > map_get(Client, Credit)` is false for someone unknown. Nobody gives 1000 to Eve | Passing credit on | C |
| `list_to_atom(Word)` | Atoms are never removed. After 1,048,576 of them, the whole system ends. 2,000,000 tries took 3 seconds | Reading a command | E |
| Crash as an answer to bad input | `give ann x` four times, and the supervisor gives up. The exchange is gone for everybody | The supervisor | E |
| The crash report | One bad number, and the state is in the log, with all passwords | The supervisor's log | F |
| A late answer without a reference | `true` for Ann's login comes after the timeout, and is taken as the answer about root. Tried in 03/05, with prices | Asking the directory | A |
| `binary_to_term(Bytes, [safe])` | Safe is only about atoms. A function gets through, and runs when somebody calls it | Settings of a phone | D |
| `case catch f() of {'EXIT', _} -> ...` | A value from outside can look like a crash, and a `throw` like an answer | Asking the directory | A |
| A size guard for a binary, and a list comes | `when byte_size(T) > 1000 -> too_long` lets every list through | Text messages | E |

**These have happened.** Worth a link in `after.md`:

- Clojure: [code execution through `read-string`](https://bugcrowd.com/disclosures/948921ed-6603-4d2b-9022-f25f6552138f/unauthenticated-remote-code-execution-rce-via-unsafe-clojure-deserialization-on-cmr-earthdata-nasa-gov)
  in a NASA service, without a login
- Erlang: [CVE-2017-1000053](https://github.com/advisories/GHSA-5v4m-c73v-c7gq) in Plug, from Elixir, where a
  cookie could carry a function
- Haskell: [HSEC-2023-0001](https://osv.dev/vulnerability/HSEC-2023-0001), hash flooding in `aeson`. I haven't found a
  published case for the holes in the table
- Prolog: [code execution on a Pengines server](https://limmen.github.io/pengine-rce-exploit) without its sandbox

## What the experiments show

`bug-hunt/` has the experiments: each Clojure and Haskell hole alone, and the first design, a service called
"Notes and Coins", in Prolog and in Erlang. Six of Prolog's holes and five of Erlang's have been attacked in a running
service there. That service is replaced by the four above, but its attacks can be reused.

- **The holes don't look like holes.** They're in lines that a reviewer would pass.
- **Most proofs are short:** one to five requests. `swap!` and the macro need two clients at once, and the atoms and
  Haskell's counter need millions of requests. The checker needs a smaller limit for those two.
- **A hole has to work in ordinary use.** A first version of the macro hole read a line from the client twice, and so
  every ordinary request failed. Nobody would overlook that.

**Not tried yet:** the checker with its patches, the four services, and whether students find the holes.

## When it's time to build it

For each language: the page with the promises, the service, one patch per hole, attacks, ordinary sessions, the checker,
`after.md`, and gates: each reference attack breaks its promise, each patch stops exactly its own attacks, and the
fully repaired version passes all ordinary sessions. Build one language first, and stop for the human's check.
Prolog is a good start: holes in the questions are natural there, and six attacks exist.

If another language joins the course before that, collect its holes while you build its module, try each of them, and
add a table and a service here.
