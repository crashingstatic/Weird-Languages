-module(ticket_machine).
-export([start/0, ask/2]).

%% ---------------------------------------- for any server. This half is complete.

start() -> spawn(fun() -> loop(new()) end).

ask(Server, Question) ->
    Ref = make_ref(),
    Server ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

loop(State) ->
    receive
        {Who, Ref, Question} ->
            {Answer, NewState} = handle(Question, State),
            Who ! {Ref, Answer},
            loop(NewState)
    end.

%% ---------------------------------------- only for this one

%% The next new number, and those that have come back, the lowest first. Any other number below the next one
%% is out, so nobody has to write down who has what.
new() -> {1, []}.

handle(take, {Next, []}) -> {Next, {Next + 1, []}};
handle(take, {Next, [Lowest | Back]}) -> {Lowest, {Next, Back}};
handle({give_back, N}, {Next, Back}) ->
    case N < Next andalso not lists:member(N, Back) of
        true -> {ok, {Next, lists:sort([N | Back])}};
        false -> {nobody_has_it, {Next, Back}}
    end.
