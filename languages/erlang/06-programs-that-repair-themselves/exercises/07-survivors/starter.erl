-module(survivors).
-export([start/2, add/2, total/1]).

%% A new counter, with a total of 0. Connect() returns a connection, and Ask(Connection, Donation) an amount.
start(_Connect, _Ask) -> ?___.

%% Adds the amount of this donation. Returns {ok, Total}, or crashed if Ask didn't survive it.
add(_Counter, _Donation) -> ?___.

%% The total. Doesn't wait for the bank.
total(_Counter) -> ?___.
