:- use_module(exercise(01/06)).

question("Can you fly from Lisbon to Paris with one stop?", one_stop(lisbon, paris), yes).
question("Can you fly from Lisbon to Madrid with one stop?", one_stop(lisbon, madrid), no).
question("Can you get from Lisbon to Madrid?", reachable(lisbon, madrid), yes).
question("Can you get from Madrid to Berlin?", reachable(madrid, berlin), yes).
question("Can you get from Rome to Paris?", reachable(rome, paris), no).
question("Can you get from Lisbon all the way to Tromso?", reachable(lisbon, tromso), yes).
question("Where can you get from Paris?", reachable(paris, To), set(To, [berlin, oslo, tromso])).
question("From where can you get to Oslo?", reachable(From, oslo),
         set(From, [berlin, lisbon, madrid, paris])).
question("Which stops are possible between Madrid and Oslo?", via(madrid, Stop, oslo),
         set(Stop, [berlin, paris])).
