-module(stale_partner).
-export([start/1, sell/1, shown/1, come_in/0, visitors/0, init/1, run/2]).

start(Count) -> supervisor:start_link(stale_partner, {shop, Count}).

%% The screen's numbers come from one particular stock. If that one is gone, so is their conversation, and the
%% screen has to begin a new one. The visitors have nothing to do with either of them.
init({shop, Count}) ->
    Start = {supervisor, start_link, [stale_partner, {numbers, Count}]},
    {ok, {#{strategy => one_for_one}, [
        #{id => numbers, start => Start, type => supervisor},
        child(visitors, fun() -> visitors(0) end)
    ]}};
init({numbers, Count}) ->
    {ok, {#{strategy => rest_for_one}, [
        child(stock, fun() -> stock(Count(), []) end),
        child(screen, fun() -> screen(ask(stock, follow)) end)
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
