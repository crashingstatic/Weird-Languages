-module(survivors).
-export([start/2, add/2, total/1]).

%% One process has everything. On its way out, for whatever reason, it leaves the total with somebody who
%% starts the next one.
start(Connect, Ask) ->
    spawn(fun() -> run(Connect, Ask, 0) end).

run(Connect, Ask, Total) ->
    Me = self(),
    {Pid, Monitor} = spawn_monitor(fun() ->
        put(total, Total),
        Connection = Connect(),
        try loop(Connection, Ask) after Me ! {saved, get(total)} end
    end),
    between(Pid, Monitor),
    Saved = receive {saved, Last} -> Last after 0 -> Total end,
    run(Connect, Ask, Saved).

%% Hands over whatever people ask, and tells them if there's no answer.
between(Pid, Monitor) ->
    receive
        {From, Request} when is_tuple(From) ->
            Pid ! {self(), Request},
            receive
                {answer, Answer} -> answer(From, Answer), between(Pid, Monitor);
                {'DOWN', Monitor, _, _, _} -> answer(From, crashed)
            end;
        {'DOWN', Monitor, _, _, _} -> gone
    end.

loop(Connection, Ask) ->
    receive
        {From, total} -> From ! {answer, get(total)};
        {From, {add, Donation}} ->
            put(total, get(total) + Ask(Connection, Donation)),
            From ! {answer, {ok, get(total)}}
    end,
    loop(Connection, Ask).

add(Counter, Donation) -> request(Counter, {add, Donation}).
total(Counter) -> request(Counter, total).

request(Counter, Request) ->
    Ref = make_ref(),
    Counter ! {{self(), Ref}, Request},
    receive {Ref, Answer} -> Answer end.

answer({Pid, Ref}, Answer) -> Pid ! {Ref, Answer}.
