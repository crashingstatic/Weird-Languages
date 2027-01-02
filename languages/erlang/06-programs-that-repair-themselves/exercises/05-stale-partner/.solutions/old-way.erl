-module(stale_partner).
-export([start/1, sell/1, shown/1, come_in/0, visitors/0, init/1, run/2]).

start(Count) -> supervisor:start_link(stale_partner, {shop, Count}).

%% Whoever dies is started again, and only they. Names lead to the new process, so nobody needs to know that
%% it has changed.
init({shop, Count}) ->
    {ok, {#{strategy => one_for_one}, [
        child(stock, fun() -> stock(Count(), []) end),
        child(screen, fun() -> screen(ask(stock, follow)) end),
        child(visitors, fun() -> visitors(0) end)
    ]}}.

child(Name, Fun) -> #{id => Name, start => {stale_partner, run, [Name, Fun]}}.

run(Name, Fun) ->
    Pid = spawn_link(Fun),
    register(Name, Pid),
    {ok, Pid}.

sell(Thing) -> ask(stock, {sell, Thing}).
shown(Thing) -> ask(screen, {shown, Thing}).
come_in() -> ask(visitors, come_in).
visitors() -> ask(visitors, how_many).

ask(Name, Question) ->
    Ref = make_ref(),
    Name ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

%% Followers are told about every change.
stock(Numbers, Followers) ->
    receive
        {From, Ref, follow} ->
            From ! {Ref, Numbers},
            stock(Numbers, [From]);
        {From, Ref, {sell, Thing}} ->
            Left = map_get(Thing, Numbers) - 1,
            [Pid ! {left, Thing, Left} || Pid <- Followers],
            From ! {Ref, ok},
            stock(Numbers#{Thing := Left}, Followers)
    end.

screen(Numbers) ->
    receive
        {left, Thing, Left} -> screen(Numbers#{Thing := Left});
        {From, Ref, {shown, Thing}} -> From ! {Ref, map_get(Thing, Numbers)}, screen(Numbers)
    end.

visitors(N) ->
    receive
        {From, Ref, come_in} -> From ! {Ref, ok}, visitors(N + 1);
        {From, Ref, how_many} -> From ! {Ref, N}, visitors(N)
    end.
