-module(test).
-export([questions/0]).
-import(who_goes_with_whom, [start/1]).
-import(lab, [wait_until/1]).

questions() -> [
    {"Bob's line goes dead. Whose call begins again?",
     fun() -> new_after_the_death_of(bob, phones) end, [bob]},
    {"The player on the left falls asleep",
     fun() -> new_after_the_death_of(left, cards) end, [dealer, left, right]},
    {"The dealer is gone", fun() -> new_after_the_death_of(dealer, cards) end, [dealer, left, right]},
    {"The pipeline loses its writer", fun() -> new_after_the_death_of(writer, pipeline) end, [writer]},
    {"The pipeline loses its parser",
     fun() -> new_after_the_death_of(parser, pipeline) end, [parser, writer]},
    {"The pipeline loses its reader",
     fun() -> new_after_the_death_of(reader, pipeline) end, [parser, reader, writer]},
    {"The first bus loses its driver",
     fun() -> new_after_the_death_of(driver1, buses) end, [driver1, guests1]},
    {"The guests of the second bus are gone",
     fun() -> new_after_the_death_of(guests2, buses) end, [guests2]}
].

%% Starts the system, kills one process, and returns the names of those that are new afterward.
new_after_the_death_of(Name, System) ->
    {ok, Supervisor} = start(System),
    Before = #{N => whereis(N) || N <- names(System)},
    [error({nobody_has_this_name, N}) || N := undefined <- Before],
    exit(whereis(Name), kill),
    wait_until(fun() -> is_pid(whereis(Name)) andalso whereis(Name) =/= map_get(Name, Before) end),
    everybody_is_back(Supervisor),
    lists:sort([N || N := Pid <- Before, whereis(N) =/= Pid]).

names(phones) -> [ann, bob, cat];
names(cards) -> [dealer, left, right];
names(pipeline) -> [reader, parser, writer];
names(buses) -> [driver1, guests1, driver2, guests2].

%% A supervisor answers only when it's done with a restart.
everybody_is_back(Supervisor) ->
    [everybody_is_back(Pid) || {_, Pid, supervisor, _} <- supervisor:which_children(Supervisor)], ok.
