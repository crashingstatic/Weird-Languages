Nobody outside ever decides anything about the balance. They ask for what they want, and the owner decides.
It deals with one message after the other, so while it checks, nobody can change anything. That's what a
lock gives you, except that here, nobody can forget it: there's no other way to the balance.

A process with `get` and `set` has an owner, too, and still loses money. Both machines ask for the balance,
both hear 100, and both set it to 0. Each of the two messages is safe. What's between them isn't. So the
question isn't who keeps the data, but who *decides*. Whatever belongs together has to be one message.

The test doesn't wait for bad luck. It stops the account until both machines have sent their first message,
and then lets it go. With real cash machines, that moment is rare. So it isn't found in tests, but later.

Now the account decides, so it must know every kind of change in advance. Next: what if it doesn't?
