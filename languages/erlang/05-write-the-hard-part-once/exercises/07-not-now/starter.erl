-module(not_now).
-export([start/0, tell/2, inside/1]).

%% If you write a gen_statem, it needs these two lines, and an export for each of your states.
%% -behaviour(gen_statem).
%% -export([init/1, callback_mode/0]).

%% A new door: a process. It's locked, and nobody is inside.
start() -> ?___.

%% Tells the door that something should happen: unlock, open, {enter, Who}, close or lock. Returns ok.
tell(_Door, _Event) -> ?___.

%% Everybody who has gone in, in order.
inside(_Door) -> ?___.
