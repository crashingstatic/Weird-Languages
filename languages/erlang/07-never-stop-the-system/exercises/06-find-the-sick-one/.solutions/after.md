Each of these took one line, because the facts are there for every process: what it does, how much memory it
has, whom it waits for. Nobody had to plan for that when the system was written.

A ping finds the processes that don't answer, and it can't say why. Ann, Ben and the innocent Dan all look
the same. And Bob, who'll bring the system down tonight, answers every time.

A wait-for graph is also how databases find transactions that block each other. They can do it because all
locks are in one table. Here, the table is the system itself.

In a real system, nobody is at rest. Then one look isn't enough for `loops`: look a few times, and compare
`reductions`, which counts how much work a process has done. And for a leak, compare two days.

To think about: two processes that wait for each other with a timeout look just the same for five seconds.
Is that a deadlock? And what about a process that waits with a plain `receive`, without a monitor?
