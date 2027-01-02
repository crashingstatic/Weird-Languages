-module(bad_network).
-export([find/1]).

find(System) -> find(System, 1).

find(_, Run) when Run > 500 -> holds;
find(System, Run) ->
    Arrivals = by_luck(System, luck:calls(Run, lists:seq(1, 1000), 60)),
    case breaks(System, Arrivals) of
        no -> find(System, Run + 1);
        _ -> {broken, shrink:smaller(fun(Some) -> breaks(System, Some) end, Arrivals)}
    end.

%% Whatever was sent can arrive at any moment, and also again. Each number chooses one of these messages.
by_luck(#{nodes := Nodes, sent := Sent} = System, Numbers) -> by_luck(System, Numbers, Nodes, lists:usort(Sent)).

by_luck(_, [], _, _) -> [];
by_luck(System, [Number | Numbers], Nodes, Sent) ->
    Arrival = lists:nth(Number rem length(Sent) + 1, Sent),
    {NewNodes, NewSent} = arrives(System, Arrival, Nodes, Sent),
    [Arrival | by_luck(System, Numbers, NewNodes, NewSent)].

%% The same without luck: does the promise break on the way? What nobody has sent can't arrive, and is left out.
breaks(#{nodes := Nodes, sent := Sent} = System, Arrivals) -> breaks(System, Arrivals, Nodes, lists:usort(Sent)).

breaks(#{promise := Promise} = System, Arrivals, Nodes, Sent) ->
    case {Promise(Nodes), Arrivals} of
        {false, _} -> {broken, []};
        {true, []} -> no;
        {true, [Arrival | Later]} ->
            case lists:member(Arrival, Sent) of
                true -> {NewNodes, NewSent} = arrives(System, Arrival, Nodes, Sent), breaks(System, Later, NewNodes, NewSent);
                false -> breaks(System, Later, Nodes, Sent)
            end
    end.

arrives(#{handle := Handle}, {To, Message}, Nodes, Sent) ->
    #{To := State} = Nodes,
    {New, NewState} = Handle(To, Message, State),
    {Nodes#{To := NewState}, lists:umerge(lists:usort(New), Sent)}.
