:- use_module(exercise(08/04)).

question("What's the lowest price from Oslo to Paris?", cheapest(oslo, paris, C), bag(C, [70])).
question("How do you fly from Oslo to Paris?", route(oslo, paris, Stops),
         bag(Stops, [[oslo, berlin, paris]])).
question("What does a round trip from Oslo cost?", cheapest(oslo, oslo, C), bag(C, [150])).
question("Can you get from Rome to Madrid?", cheapest(rome, madrid, _), no).
question("What's the lowest price from Berlin to Rome?", cheapest(berlin, rome, C), bag(C, [50])).
question("How do you fly from Oslo to Athens?", route(oslo, athens, Stops),
         bag(Stops, [[oslo, berlin, lisbon, rome, athens]])).
question("From where can you get to Athens for 150 or less?",
         ( cheapest(From, athens, C), C =< 150 ),
         bag(From-C, [rome-60, lisbon-30, berlin-110, paris-110, oslo-150])).
