# Exercise 06: Unused Rules

## What you're learning

An access policy grows. Someone adds a rule for a project, the project ends, and the rule stays.
Every rule that nobody needs is one that an attacker might. But who dares to delete one?

You have a list of all accesses from last year. For each rule you'd like to know whether **any of
these was allowed because of it**. Your coverage machine from 07/09 of the Haskell module can't tell
you. It writes down what ran, and to decide about one access, the program goes through nearly every
rule.

## The problem

Write `unused(Module, Goals, Rule)`: no proof of any of the Goals uses this Rule. Rule is
`Head-Body`, with a real body. (Facts don't count here.) If a goal has several proofs, all rules
in them are used. If it has none, it uses nothing.

`rule_in(Module, Rule)` in the starter goes through all rules in the module. The policy is in
[programs.pl](programs.pl).

## The interface

```prolog
unused(+Module, +Goals, -Rule)
```

`why` comes from 07/05.

## Hints

- A step in a proof has a goal, and the goals of its conditions. A rule that fits both was used.
- `\+` lets you ask "would this fit?" without filling in anything.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/06`.

## After it passes

You didn't measure anything while the policy ran. You took the reasons and looked for the ones
that never came up.

[.solutions/old-way.pl](.solutions/old-way.pl) counts, as a coverage tool does: a rule is used if
it was tried. It finds the rule that nobody ever came near. The other one was tried for every
single access, and never said yes. "It ran" and "it mattered" are different questions, and only a
proof answers the second.
