A fun travels with the values of the variables that it uses, and nothing else. So the question is always which
side of `fun() ->` a line stands on. Counting belongs inside, because its input is over there. Looking up the
favorite word belongs outside, because that map is here. And `node()` gives two different answers.

In Clojure's 08/09, you found out that a function keeps its environment. Here you've seen what that weighs.

Starting a process on another machine looks the same as starting one here, and so do messages. Nothing in the
code says which ones are slow. Nothing says either which ones may never arrive. The rest of this aspect is
about that.
