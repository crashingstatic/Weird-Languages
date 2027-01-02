-module(who_goes_with_whom).
-export([system/1, start/1, init/1, part/1]).

%% If one process dies, who has to start again with it? Replace each ?___.
system(phones) -> {?___, [ann, bob, cat]};
system(cards) -> {?___, [dealer, left, right]};
system(pipeline) -> {?___, ?___};
system(buses) -> {?___, ?___}.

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
