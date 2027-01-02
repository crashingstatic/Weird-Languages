One crash tells you nothing. Many crashes in a short time do. That's all a supervisor knows, and it's enough:
`#{strategy => one_for_one, intensity => 5, period => 60}` is this exercise in the real one.

Your cases left only a few pairs of numbers. Three crashes in a row must be fine, and twelve within a minute
must not be. If you don't choose, you get 1 and 5 seconds. With that, two crashes in a row end everything, and
the wrong password is tried for the rest of the year.

Longer and longer pauses are a good idea for somebody else's server, because they spare it. But nobody finds
out. The process is "starting", today and next week. To give up is louder, and it's also a question: does
somebody above me know more? With a new password, yes. If not, they give up as well, and in the end the
program stops, with the reason in its last message.

So a tree of supervisors tries the small repair first, and then a bigger one. Each level throws away more,
and starts from a state that's further back.
