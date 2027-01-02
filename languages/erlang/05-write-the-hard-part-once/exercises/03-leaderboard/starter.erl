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

%% The best one first.
handle_call(table, _From, Wins) ->
    {reply, lists:reverse(lists:keysort(2, maps:to_list(Wins))), Wins};
%% The leader is the first one in the table.
handle_call(leader, _From, Wins) ->
    [{Name, _} | _] = table(self()),
    {reply, Name, Wins};
%% There's nothing to answer, so this only changes the state.
handle_call({forget, Name}, _From, Wins) ->
    {noreply, maps:remove(Name, Wins)}.

handle_cast({won, Name}, Wins) ->
    {noreply, Wins#{Name => maps:get(Name, Wins, 0) + 1}}.
