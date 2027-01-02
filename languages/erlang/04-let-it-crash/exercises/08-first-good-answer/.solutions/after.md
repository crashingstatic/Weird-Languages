In 07, a link was right, because one crash should end everything. Here it would end everything, too, and a
monitor would leave those who hang behind when you're gone. What you want is a link in one direction:
the leader survives the others, and the others don't survive the leader. That's what `trap_exit` does.
Remember the pair: in aspect 06, every supervisor is built like that.

The familiar way isn't wrong as long as mirrors are either up or down. It asks the next one when it knows
that this one has failed. But someone who hangs never says so. A timeout for each would help, and then
you'd pay it on every day on which the first mirror hangs.

Asking everybody costs something as well: three requests for one answer. Google's servers ask a second
machine only if the first hasn't answered after a time in which 95% of all answers come. That's called a
hedged request. It adds a few percent of load, and most of the long waits are gone.
