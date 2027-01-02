-module(survivors).
-export([start/2, add/2, total/1]).

%% Two processes. One has the total, and only ever adds numbers. The other one has the connection, and does
%% everything that could go wrong.
start(Connect, Ask) ->
    spawn(fun() ->
        process_flag(trap_exit, true),
        NewTeller = fun() -> spawn_link(fun() -> teller(Connect(), Ask) end) end,
        keep(NewTeller, NewTeller(), 0, [])
    end).

add(Counter, Donation) -> request(Counter, {add, Donation}).
total(Counter) -> request(Counter, total).

request(Counter, Request) ->
    Ref = make_ref(),
    Counter ! {{self(), Ref}, Request},
    receive {Ref, Answer} -> Answer end.

%% Waiting has everybody whose donation is with the teller, the oldest first. What the teller has said always
%% arrives before the news of its death. So if it's dead, those who are still waiting don't count.
keep(NewTeller, Teller, Total, Waiting) ->
    receive
        {From, total} ->
            answer(From, Total),
            keep(NewTeller, Teller, Total, Waiting);
        {From, {add, Donation}} ->
            Teller ! {amount, self(), Donation},
            keep(NewTeller, Teller, Total, Waiting ++ [{From, Donation}]);
        {Teller, Amount} ->
            [{From, _} | Others] = Waiting,
            answer(From, {ok, Total + Amount}),
            keep(NewTeller, Teller, Total + Amount, Others);
        {'EXIT', Teller, _} ->
            %% The first one was its last. The others were only in the queue, so the next teller gets them.
            {Killers, Others} = lists:split(min(1, length(Waiting)), Waiting),
            [answer(From, crashed) || {From, _} <- Killers],
            Next = NewTeller(),
            [Next ! {amount, self(), Donation} || {_, Donation} <- Others],
            keep(NewTeller, Next, Total, Others)
    end.

answer({Pid, Ref}, Answer) -> Pid ! {Ref, Answer}.

teller(Connection, Ask) ->
    receive {amount, Counter, Donation} -> Counter ! {self(), Ask(Connection, Donation)} end,
    teller(Connection, Ask).
