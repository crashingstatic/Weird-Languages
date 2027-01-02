:- use_module(exercise(01/06)).

question("Can you get from Lisbon to Madrid?", reachable(lisbon, madrid), yes).
question("Can you get from Rome to Paris?", reachable(rome, paris), no).
question("Can you get from Lisbon all the way to Tromso?", reachable(lisbon, tromso), yes).
question("From where can you get to Oslo?", reachable(From, oslo),
         set(From, [berlin, lisbon, madrid, paris, rome])).
question("Which routes lead from Madrid to Berlin?", route(madrid, berlin, Route),
         bag(Route, [stop(paris, direct), stop(rome, direct)])).
question("Which routes lead from Lisbon to Tromso?", route(lisbon, tromso, Route),
         bag(Route, [stop(madrid, stop(paris, stop(berlin, stop(oslo, direct)))),
                     stop(madrid, stop(rome, stop(berlin, stop(oslo, direct))))])).
question("Where can this route end?", route(lisbon, To, stop(_, stop(paris, _))),
         set(To, [berlin, oslo, tromso])).
question("Where can you get from Lisbon with one stop?", one_stop(lisbon, To),
         set(To, [paris, rome])).
question("Which stops are possible between Madrid and Oslo?", via(madrid, Stop, oslo),
         set(Stop, [berlin, paris, rome])).
