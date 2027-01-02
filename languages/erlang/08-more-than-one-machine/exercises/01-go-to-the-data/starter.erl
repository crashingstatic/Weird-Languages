-module(go_to_the_data).
-export([words/1, most/1, favorite/3]).

%% How many words do these machines have together?
words(Machines) ->
    Texts = [on(M, fun() -> persistent_term:get(text) end) || M <- Machines],
    lists:sum([length(split(Text)) || Text <- Texts]).

%% Which machine has the most words?
most(Machines) ->
    Name = node(),
    {_, Machine} = lists:max([on(M, fun() -> {length(split(persistent_term:get(text))), Name} end) || M <- Machines]),
    Machine.

%% How often does User's favorite word occur on all of these machines together? Favorites is a map with the
%% favorite word of everyone who uses the library.
favorite(Machines, User, Favorites) ->
    lists:sum([on(M, fun() ->
        #{User := Word} = Favorites,
        length([W || W <- split(persistent_term:get(text)), W =:= Word])
    end) || M <- Machines]).

%% Runs Fun on a machine, and returns what it returns there.
on(Machine, Fun) ->
    Me = self(),
    Ref = make_ref(),
    spawn(Machine, fun() -> Me ! {Ref, Fun()} end),
    receive {Ref, Value} -> Value end.

split(Text) -> binary:split(Text, <<" ">>, [global]).
