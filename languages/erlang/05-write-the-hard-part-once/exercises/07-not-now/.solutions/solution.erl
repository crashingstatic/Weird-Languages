-module(not_now).
-behaviour(gen_statem).
-export([start/0, tell/2, inside/1]).
-export([init/1, callback_mode/0, locked/3, shut/3, open/3]).

start() -> {ok, Door} = gen_statem:start(not_now, [], []), Door.
tell(Door, Event) -> gen_statem:cast(Door, Event).
inside(Door) -> gen_statem:call(Door, inside).

callback_mode() -> state_functions.
init([]) -> {ok, locked, []}.

%% Each state says what it can do now. Everything else is for later.
locked(cast, unlock, Inside) -> {next_state, shut, Inside};
locked(Type, Event, Inside) -> not_now(Type, Event, Inside).

shut(cast, open, Inside) -> {next_state, open, Inside};
shut(cast, lock, Inside) -> {next_state, locked, Inside};
shut(Type, Event, Inside) -> not_now(Type, Event, Inside).

open(cast, {enter, Who}, Inside) -> {keep_state, [Who | Inside]};
open(cast, close, Inside) -> {next_state, shut, Inside};
open(Type, Event, Inside) -> not_now(Type, Event, Inside).

%% gen_statem keeps what's postponed. Whenever the state changes, it tries all of it again, the oldest first.
not_now({call, From}, inside, Inside) -> {keep_state_and_data, [{reply, From, lists:reverse(Inside)}]};
not_now(cast, _, _) -> {keep_state_and_data, [postpone]}.
