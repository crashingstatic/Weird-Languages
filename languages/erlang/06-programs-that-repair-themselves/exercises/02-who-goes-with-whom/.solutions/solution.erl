-module(who_goes_with_whom).
-export([system/1, start/1, init/1, part/1]).

%% Where the order matters, whoever depends on others comes after them.
system(phones) -> {one_for_one, [ann, bob, cat]};
system(cards) -> {one_for_all, [dealer, left, right]};
system(pipeline) -> {rest_for_one, [reader, parser, writer]};
system(buses) -> {one_for_one, [{rest_for_one, [driver1, guests1]}, {rest_for_one, [driver2, guests2]}]}.

%% ---------------------------------------------------------------- how it's started. Don't change this

start(System) -> supervisor:start_link(who_goes_with_whom, system(System)).

init({Strategy, Parts}) -> {ok, {#{strategy => Strategy}, [child(Part) || Part <- Parts]}}.

child({Strategy, Parts}) ->
    Group = {Strategy, Parts},
    #{id => Group, start => {supervisor, start_link, [who_goes_with_whom, Group]}, type => supervisor};
child(Name) ->
    #{id => Name, start => {who_goes_with_whom, part, [Name]}}.

part(Name) ->
    Pid = spawn_link(fun() -> receive never -> ok end end),
    register(Name, Pid),
    {ok, Pid}.
