# Bug Hunt: a proposal

**Status: a design with two prototypes. Nothing here is in front of students yet.** The human decides about the
format first.

Every language makes some mistakes impossible, and others easy. This is about the second kind: security holes
that a careful programmer puts into a Clojure, Haskell, Prolog or Erlang program *because* of what the
language is like. Injection into SQL, a missing check, or `../` in a path are in every language, so they
aren't in here.

## The idea: one service, four languages

There's one small service, **Notes and Coins**, and one page that says what it does and what it promises. Each
module gets its own version of it: 80 to 150 lines, written the way people write in that language, and full of
that language's own holes. The requests are the same lines of text everywhere:

```
login ann tulip        pay bob 5          block eve
read 1                 write 3 ann,bob lunch at one
```

So nothing distracts from the language. Whoever has found eight holes in the Clojure version finds none of them in
the Haskell version, and eight others there. That comparison is the point.

**What the service promises, in all four:**

1. You're only who you can prove to be.
2. A note is for its owner, its readers, and root.
3. The sum of all coins never changes. Nobody spends what they don't have.
4. Whoever is blocked can do nothing.
5. No request runs code on the server.
6. No request keeps the others waiting, or ends the service.
7. Passwords don't show up in answers or in the log.

## What a student does

For each hole, three steps. Only the number of holes is given.

1. **Find it.** Read the program. No hints about where, or which promise.
2. **Prove it.** Write the requests that break a promise, one per line, into `attacks/1.txt`. The checker plays
   them, and says which promise broke. It doesn't trust the service for that: it compares sums, notes and the
   log itself. Two attacks that use the same hole count once.
3. **Repair it.** Change the service. The checker plays all attacks again, its own included, and a set of
   ordinary sessions, which must still work.

How does the checker know that two attacks use the same hole? The reference has one small patch per hole. An attack
belongs to the hole whose patch stops it. The same patches prove that every hole is real, and that it can be
repaired alone.

This fits the rules of the course: it's a puzzle, tests check behavior, and nobody searches the student's source.
It's also what a researcher does: a finding without a proof doesn't count.

**Where it goes:** `languages/<language>/bug-hunt/`, next to the capstone, and after aspect 08. It's optional,
and nothing else depends on it. Each module stands alone, so each has its own copy of the one-page spec and of the
ordinary sessions. At the end of each hunt, `after.md` has one question: *which of these could happen in the other
languages that you know, and what would prevent it there?*

## The holes

Everything in these tables was tried in the versions that the course uses: Clojure 1.12, GHC 9.10.3, SWI-Prolog 11.0.4
and OTP 29.2.1. "Prototype" means that the whole attack runs against a working service in `bug-hunt/`. The
others were tried alone, in `bug-hunt/clojure/candidates.clj` and `bug-hunt/haskell/`.

### Clojure: data that's code, `nil` that means yes, and values that aren't there yet

| Hole | What happens | Promise |
|------|--------------|---------|
| `read-string` for a request | `#=(java.lang.System/getProperty "user.dir")` runs while it's being *read* | 5 |
| `(contains? readers id)`, and `readers` is a vector | It asks for an index. Reader 0 is always in, and 501 never | 2 |
| `(every? granted (:needs note))` | `:needs` is missing or spelled differently, so it's `nil`. Every element of nothing is granted | 2 |
| `(binding [*user* ann] (filter visible? notes))` | The lazy list is looked at after `binding` is over, with somebody else's rights | 2 |
| `swap!` with a function that pays | With 8 threads, it ran 7000 to 8000 times for 4000 changes. Each repeat pays again | 3 |
| A macro that uses its argument twice | The check sees `/srv/a`, and the use gets `/etc/shadow` | 2 |
| `{:pre [(pos? n)]}` as the check for a payment | Gone if the program is compiled with `*assert*` off. Then `-5` is paid | 3 |
| `(try (map parse xs) (catch ...))` | The error comes later, outside of `try` | 6 |
| `(merge account changes)` | `{:role :admin}` comes in with the new address | 1 |

### Haskell: checks that nobody computes, and types that say less than you think

| Hole | What happens | Promise |
|------|--------------|---------|
| `Payment (checked n) note` | Nobody looks at the amount, so `checked` never runs. "paid" | 3 |
| `try (pure (read line))` | `try` sees no error, since nothing has been computed. It comes later, in another place | 6 |
| A derived `Read` for requests | Six pairs of parentheses take 0.2 s, and each pair makes it 7 to 8 times slower. 12 took more than 5 s | 6 |
| A module that hides the constructor, and exports the field | `e { text = "anything" }` changes a checked value, with no constructor in sight | 1, 3 |
| `deriving Read` for a checked type | `read` makes one without the check | 1, 3 |
| `fromIntegral` between number types | 4294967301 becomes 5, and 300 becomes 44. The check saw the large one | 3 |
| `read "NaN"` as an amount | `n > 100` is false, and so is `n <= 100`. In a `Map`, it can be stored and never found | 3 |
| `forkIO` for the log | An exception ends that thread only. The service goes on without a log | 7 |
| `modifyIORef counter (+ 1)` for each request | 3 million requests later, 600 MB of sums that nobody has computed | 6 |
| `deriving Show` for an account | The password is in the log | 7 |

### Prolog: every question may also be an answer

| Hole | What happens | Promise |
|------|--------------|---------|
| `account(Name, Password, _)` with terms from the client | `login root P`: a variable matches every password. *Prototype* | 1 |
| A cut that relies on an open answer | `rights(X, none) :- blocked(X), !.` is skipped if somebody asks `rights(root, all)`. *Prototype* | 4 |
| A grammar that can go back | Somebody has 15 coins and pays 50. 50 is too much, so it reads `5` and a comment. *Prototype* | 3 |
| `retract`, and then something fails | Backtracking undoes everything, except this. Pay somebody who doesn't exist, and the coins are gone. *Prototype* | 3 |
| A list of forbidden goals | The goal is put together later, from `sh` and `ell`. At the time of the check, it's a variable. *Prototype* | 5 |
| `read Id` with a variable | The service looks for a note that the client may read. That may be right, or a leak. *Prototype* | 2 |
| `memberchk(admin, Roles)` with a list from outside | `[guest\|_]` has room for an admin. The check puts one in | 1, 2 |
| `X #> 5` as a check | No number, and still yes. Even `X #> Y, Y #> X` says yes | 3 |
| `assertz` of a term from outside | It was supposed to be a fact, and is a rule | 5 |

### Erlang: everything can be compared, and a crash is an event

| Hole | What happens | Promise |
|------|--------------|---------|
| `Level >= 5`, and the level is missing | `undefined >= 5` is true. So is `"17" >= 18`. Every atom and every text is more than every number. *Prototype* | 2 |
| A guard that crashes | `when N > map_get(Client, Coins)` is false for someone unknown. Nobody pays 1000 coins to Eve. *Prototype* | 3 |
| `list_to_atom(Word)` | Atoms are never removed. After 1,048,576 of them, the whole system ends. 2 seconds were enough. *Prototype* | 6 |
| Crash as an answer to bad input | `pay ann x` four times, and the supervisor gives up. The service is gone for everybody. *Prototype* | 6 |
| The crash report | One bad number, and the state is in the log, with all passwords. *Prototype* | 7 |
| A late answer without a reference | `true` for Ann's login comes after the timeout, and is taken as the answer about root. Tried in 03/05, with prices | 1 |
| `binary_to_term(Bytes, [safe])` | Safe is only about atoms. A function gets through, and runs when somebody calls it | 5 |
| `case catch f() of {'EXIT', _} -> ...` | A value from outside can look like a crash, and a `throw` like an answer | 1 |
| A size guard for a binary, and a list comes | `when byte_size(T) > 1000 -> too_long` lets every list through | 6 |

**These have happened.** Worth a link in `after.md`:

- Clojure: [code execution through `read-string`](https://bugcrowd.com/disclosures/948921ed-6603-4d2b-9022-f25f6552138f/unauthenticated-remote-code-execution-rce-via-unsafe-clojure-deserialization-on-cmr-earthdata-nasa-gov)
  in a NASA service, without a login
- Erlang: [CVE-2017-1000053](https://github.com/advisories/GHSA-5v4m-c73v-c7gq) in Plug, from Elixir, where a
  cookie could carry a function
- Haskell: [HSEC-2023-0001](https://osv.dev/vulnerability/HSEC-2023-0001), hash flooding in `aeson`. I haven't found a
  published case for the holes in the table
- Prolog: [code execution on a Pengines server](https://limmen.github.io/pengine-rce-exploit) without its sandbox

## What the prototypes show

- **The holes don't look like holes.** In the Prolog version, all six are in lines that a reviewer would pass.
- **The same service works in two languages that have little in common**, and not one hole is shared.
- **Proofs are short:** one to five requests each.

What they don't show yet: the checker with its patches, and whether students find the holes. In the Prolog
version, the condition language for `find` is a bit forced. It needs a better reason to exist.

## Open questions for the human

1. Is one service in four languages right, or would you rather have many tiny programs with one hole each? I
   recommend the service: reading real code is half of the skill. Tiny programs give the answer away.
2. Eight holes per language, or all that are in the tables?
3. Should the student repair the holes too, or is the proof enough? I recommend both. Several repairs are
   harder than the attack.

## If it gets built

Per language: the spec page, the service, one patch per hole, attacks, ordinary sessions, the checker, `after.md`,
and gates: each reference attack breaks its promise, each patch stops exactly its own attacks, and the fully repaired
version passes all ordinary sessions. Start with Prolog or Erlang, since their prototypes exist, and stop for a
check before the others.
