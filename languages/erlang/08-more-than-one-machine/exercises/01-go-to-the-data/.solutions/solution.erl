-module(go_to_the_data).
-export([words/1, most/1, favorite/3]).

%% The text stays where it is. Only the number travels.
words(Machines) ->
    lists:sum([on(M, fun() -> length(split(persistent_term:get(text))) end) || M <- Machines]).

%% node() has to run over there.
most(Machines) ->
    {_, Machine} = lists:max([on(M, fun() -> {length(split(persistent_term:get(text))), node()} end) || M <- Machines]),
    Machine.

%% This one has to happen here, before the fun leaves. Otherwise it takes the whole map along.
favorite(Machines, User, Favorites) ->
    #{User := Word} = Favorites,
    lists:sum([on(M, fun() ->
        length([W || W <- split(persistent_term:get(text)), W =:= Word])
    end) || M <- Machines]).

%% Runs Fun on a machine, and returns what it returns there.
on(Machine, Fun) ->
    Me = self(),
    Ref = make_ref(),
    spawn(Machine, fun() -> Me ! {Ref, Fun()} end),
    receive {Ref, Value} -> Value end.

split(Text) -> binary:split(Text, <<" ">>, [global]).
