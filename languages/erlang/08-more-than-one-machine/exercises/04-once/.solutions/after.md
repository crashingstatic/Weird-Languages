From outside, a lost request and a lost answer look the same. So the client has to ask again, and the server
has to recognize that it's the *same* question. Only the client knows that. It says so with a number that it
chooses before the first try, and keeps.

The server has to remember the answer, too. Somebody who asks for a ticket again must get the ticket that they
have already, and no "you've been here before".

There's no "exactly once" for messages. There's "at least once", and a receiver that can take that. Payment
services call this number an idempotency key, and expect one with each payment.

The client can wait as short or as long as it likes. Impatience costs a few messages, and never money.

To think about: this server remembers every answer forever. When may it forget one?
