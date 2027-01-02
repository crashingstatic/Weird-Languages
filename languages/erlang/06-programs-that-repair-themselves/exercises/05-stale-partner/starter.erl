-module(stale_partner).
-export([start/1, sell/1, shown/1, come_in/0, visitors/0, init/1]).

%% Starts the whole shop. Count() returns what's on the shelves: a map from each thing to a number.
%% Returns {ok, Supervisor}.
start(_Count) -> ?___.

%% What the supervisor calls. Its argument is whatever you gave to start_link.
init(_) -> ?___.

%% The stock has one less of this thing. Returns ok.
sell(_Thing) -> ?___.

%% The number that the screen shows, also if the stock is busy.
shown(_Thing) -> ?___.

%% One more visitor. Returns ok.
come_in() -> ?___.

%% How many visitors there have been.
visitors() -> ?___.
