# Exercise 04: All at Once

## What you're learning

You know everything you need for this one. Now you put it together yourself.

## The problem

The front page of a shop has ten parts: the prices, the reviews, the weather, and so on. Each comes from
another server, and takes up to half a second. Someone asks for one part after the other, so customers
wait for five seconds.

The page should be ready as soon as its slowest part is. In a year, there may be 200 parts, and that
should still be true.

Each part is a function without arguments, which returns the part:

```erlang
all([fun() -> prices(4711) end, fun() -> reviews(4711) end])   % [Prices, Reviews]
```

Nobody can say which part is ready first. But the page needs them in the order of the list.

None of the functions crashes. What to do if one does is a question for the next aspect.

## The interface

```erlang
all(Funs)   % the results, in the order of the functions
```

Whatever else is in the caller's mailbox is none of your business.

Search for: parallel map.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/04`.
