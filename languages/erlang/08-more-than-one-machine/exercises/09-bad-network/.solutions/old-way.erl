-module(bad_network).
-export([find/1]).

%% Tries 1000 different orders. Every message arrives, sooner or later, and then the promise must be true.
find(System) -> find(System, 1).

find(_, Run) when Run > 1000 -> holds;
find(#{nodes := Nodes, sent := Sent} = System, Run) ->
    {Arrivals, After} = deliver(System, Nodes, Sent, rand:seed_s(exsss, Run), []),
    case holds(System, After) of
        true -> find(System, Run + 1);
        false -> {broken, Arrivals}
    end.

deliver(_, Nodes, [], _, Arrivals) -> {lists:reverse(Arrivals), Nodes};
deliver(#{handle := Handle} = System, Nodes, OnTheWay, Luck, Arrivals) ->
    {N, NewLuck} = rand:uniform_s(length(OnTheWay), Luck),
    {To, Message} = Arrival = lists:nth(N, OnTheWay),
    {New, State} = Handle(To, Message, maps:get(To, Nodes)),
    deliver(System, Nodes#{To := State}, lists:delete(Arrival, OnTheWay) ++ New, NewLuck, [Arrival | Arrivals]).

holds(#{promise := Promise}, Nodes) -> Promise(Nodes).
