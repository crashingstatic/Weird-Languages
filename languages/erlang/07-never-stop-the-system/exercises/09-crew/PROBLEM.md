# Exercise 09: Many Hands

## What you're learning

You've written all the parts of a pool that nothing can stop: work that creates more work (02/10), and limits
for code that you don't trust (04/10). Now see how little is missing.

## The problem

A service tests programs that strangers have sent in. There are many jobs, and a few workers. Most jobs are
done quickly. But some never end, some eat all the memory, some crash, and some kill whoever works on them.

- There are as many workers as the options say. They're all busy as long as there's enough to do, and there
  are never more jobs under way than workers.
- A job that takes too long only holds up one worker. All the others go on with whatever is there.
- Each try has the limits `time` and `memory`, as in your `cage`.
- If a try fails, no matter how, the job gets another one, until it has had `tries` of them. Then the crew
  gives it up, and says why the last try failed.
- Every job is in the result once, in the order of the list. If two jobs are equal, each of them counts.

```erlang
Limits = #{workers => 2, time => 1000, memory => 10_000_000, tries => 3},
run(fun(N) -> 100 div N end, [5, 0, 20], Limits)
% [{5, {ok, 20}}, {0, {gave_up, {crashed, {badarith, [...]}}}}, {20, {ok, 5}}]
```

## The interface

```erlang
run(Work, Jobs, Limits)   % [{Job, {ok, Value}} or {Job, {gave_up, Why}}]
```

`Why` is what your `cage` says about the last try: `{crashed, {Reason, Stack}}`, `too_long` or `too_big`.

Search for: work stealing, `simple_one_for_one`.

**The capstone uses this one.** There, your crew runs the steps of ten thousand programs.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/09`. If your `crawl` or
`cage` isn't done yet, `./check --use-solutions 07/09` uses the reference versions.
