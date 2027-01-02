For a program, it's nine o'clock if everybody it asks says so. So the clock only has to remember a number,
and who wants to hear from it when. A day is as short as an hour, and a busy machine makes no difference.

A wrapper around the real timers has the same five functions. But then `pass` can only wait, and the
test still takes an hour. The trick wasn't to hide the clock behind functions. It was to take the time
away from the machine and give it to the test.

Is it honest to test with a clock that isn't real? The program can't tell the two apart, because it
only ever gets messages. And in a real program, a small process would call `pass` every few milliseconds,
with the time that has really passed.

It has a limit that you should know. If somebody wants to be reminded every minute, and asks for the next
reminder each time, then `pass(C, 3600000)` reminds them once, and not 60 times. By the time they ask
again, it's an hour later. A test that wants all 60 must let the minutes pass one by one.
