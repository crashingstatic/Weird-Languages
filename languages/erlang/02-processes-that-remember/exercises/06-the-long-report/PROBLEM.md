# Exercise 06: The Long Report

## What you're learning

A process deals with one message after the other. That has protected you for two exercises. Now it gets in
the way.

## The problem

A shop has one process that knows what's been sold. The cash desks tell it about every sale, and get the
number of the receipt. The manager sometimes wants a report, which is a function of everything that has
been sold.

The function takes three minutes. During that time, nobody could buy as much as a newspaper.

Write a shop in which the report may take as long as it likes. Nobody else has to wait for it. And the
report must be right: it's about what had been sold **when the manager asked**. Whatever is sold in the
meantime is for the next one.

## The interface

```erlang
start(Report)      % a new shop: a process. Report(Items) makes a report
sell(Shop, Item)   % the number of the receipt: 1 for the first sale, and so on
report(Shop)       % waits for Report(Items), and returns it. Items has everything sold so far, oldest first
```

`sell` and `report` both wait for an answer. Only one of them may wait long.

Search for: asynchronous reply.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/06`.
