Only a call with the module's name looks for the newest version. `south(Count + 1)` is a jump inside the
version in which the process already is, so it stays there until somebody throws it away. That's also why
it's safe: a process changes versions between two visitors, and never in the middle of something.

`fun one_more/1` is the same mistake in disguise. It's a function of *this* version, and the gate at the
west keeps it in its state. The gate itself moves on every night, and carries a function with it that's
gone one day. `fun stuck_in_the_past:one_more/1` is only a name, and it's looked up each time.

Did you notice how long it took until something happened? The first new version harmed nobody. In a real
system, it's the *next* release that breaks it, weeks later, and that one is innocent.

To think about: if nobody comes through the south gate for two nights, even a correct gate would be killed.
Why? And what could you do right after loading?
