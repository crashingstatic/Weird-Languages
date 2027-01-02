-module(leaderboard).
-behaviour(gen_server).
-export([start/0, won/2, table/1, leader/1, forget/2]).
-export([init/1, handle_call/3, handle_cast/2]).

start() -> {ok, Board} = gen_server:start(leaderboard, [], []), Board.

won(Board, Name) -> gen_server:cast(Board, {won, Name}).
table(Board) -> gen_server:call(Board, table).
leader(Board) -> gen_server:call(Board, leader).
forget(Board, Name) -> gen_server:call(Board, {forget, Name}).

%% The state is a map from names to numbers.
init([]) -> {ok, #{}}.

%% In here, we are the server. It has the state, and doesn't need to ask anyone for it.
handle_call(table, _From, Wins) ->
    {reply, sorted(Wins), Wins};
handle_call(leader, _From, Wins) ->
    [{Name, _} | _] = sorted(Wins),
    {reply, Name, Wins};
%% Somebody waits for every call, even if there's nothing to say.
handle_call({forget, Name}, _From, Wins) ->
    {reply, ok, maps:remove(Name, Wins)}.

handle_cast({won, Name}, Wins) ->
    {noreply, Wins#{Name => maps:get(Name, Wins, 0) + 1}}.

%% The best one first.
sorted(Wins) -> lists:reverse(lists:keysort(2, maps:to_list(Wins))).
