:- module(a08_cheapest_route, [cheapest/3, route/3]).

fare(oslo, berlin, 40).
fare(oslo, paris, 90).
fare(berlin, paris, 30).
fare(berlin, rome, 60).
fare(berlin, lisbon, 80).
fare(lisbon, rome, -30).
fare(paris, oslo, 80).
fare(paris, rome, 50).
fare(rome, athens, 60).
fare(athens, berlin, 45).

% The old way: Dijkstra's algorithm. The queue has Cost-Stops, with the newest stop in front.
cheapest(From, To, Cost) :- best(From, To, Cost, _).
route(From, To, Stops) :- best(From, To, _, Backward), reverse(Backward, Stops).

best(From, To, Cost, Stops) :-
    findall(Price-[City, From], fare(From, City, Price), Queue), search(Queue, [], To, Cost, Stops).

search(Queue, Done, To, Cost, Stops) :-
    msort(Queue, [Cost0-[City|Before]|Rest]),
    (   member(City, Done) -> search(Rest, Done, To, Cost, Stops)
    ;   City = To -> Cost = Cost0, Stops = [City|Before]
    ;   findall(C-[Next, City|Before], ( fare(City, Next, Price), C is Cost0 + Price ), New),
        append(New, Rest, Queue1),
        search(Queue1, [City|Done], To, Cost, Stops) ).
