A sum can't be merged twice, so the count isn't a sum. It keeps one entry per door, and adds them up only when
somebody asks. For one door, two entries are never in conflict: one is older, and it's always the lower one.

That breaks as soon as somebody leaves, because then the newer number can be the lower one. Two numbers that
only grow, one for each direction, repair it.

In Haskell's 05/03, you wrote down laws about combining: the grouping doesn't matter, and the order need not.
Here, a third one counts: merging something with itself changes nothing. An operation that obeys all three
can't be hurt by a network, however late, often and mixed up it delivers. That's why nobody has to ask, wait
or agree here. In exercise 06, somebody had to be the boss.

Question: you wrote those laws in Haskell to find mistakes. What did they do for you here?
