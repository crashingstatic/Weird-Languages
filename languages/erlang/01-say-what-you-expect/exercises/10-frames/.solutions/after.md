"Is there a whole packet yet?" is the same question as "does the pattern fit?". If it doesn't, keep
the bytes and ask again when there are more. Where the pieces were cut never matters.

The last clause is the interesting one. "Not yet" and "never" look the same if you end with a clause
for everything else: a wrong version would be kept, and the receiver would wait forever, while its
memory fills up. That's exercise 05 again. Here, a wrong byte fits no clause at all.

On your own machine, one `send` usually arrives as one piece. So a program that gets this wrong
passes its tests, and fails on a slow connection.

That's the end of aspect 01. All of this was one program, in one piece. If it stops, everything
stops. In aspect 02, there are many.
