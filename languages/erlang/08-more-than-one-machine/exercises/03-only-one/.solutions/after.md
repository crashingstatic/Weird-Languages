There's no question "is there one already?" in this program. Two machines could ask it at the same moment, and
both would hear "no". Taking the name is the question and the decision in one step, as with the account in
02/04.

There's a small gap left: the winner may die just before the loser looks it up, and then `whereis_name` says
`undefined`. To think about: what should the loser do then?

And the last question had two winners. `global` asks every machine that it can reach, and it couldn't reach the
other one. When the connection is back, it notices that a name exists twice, and kills one of the two. Until
then, both have worked, and nobody knew. You can't repair that by asking more carefully, because of exercise
02: the other machine looks dead. The name isn't enough, and 06 has something better.
