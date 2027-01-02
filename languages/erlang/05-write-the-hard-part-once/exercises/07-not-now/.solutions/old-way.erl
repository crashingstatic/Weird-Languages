-module(not_now).
-behaviour(gen_server).
-export([start/0, tell/2, inside/1]).
-export([init/1, handle_call/3, handle_cast/2]).

start() -> {ok, Door} = gen_server:start(not_now, [], []), Door.
tell(Door, Event) -> gen_server:cast(Door, Event).
inside(Door) -> gen_server:call(Door, inside).

init([]) -> {ok, #{door => locked, inside => [], early => []}}.

handle_call(inside, _From, #{inside := Inside} = State) -> {reply, lists:reverse(Inside), State}.

%% What comes too early goes into a buffer. After every change, see what's possible now.
handle_cast(Event, #{door := Door, early := Early} = State) ->
    case happen(Event, State) of
        too_early -> {noreply, State#{early := Early ++ [Event]}};
        #{door := Door} = NewState -> {noreply, NewState};
        NewState -> {noreply, replay(Early, NewState#{early := []})}
    end.

replay([Event | Rest], #{early := Early} = State) ->
    case happen(Event, State) of
        too_early -> replay(Rest, State#{early := Early ++ [Event]});
        NewState -> replay(Rest, NewState)
    end;
replay([], State) -> State.

happen(unlock, #{door := locked} = State) -> State#{door := shut};
happen(open, #{door := shut} = State) -> State#{door := open};
happen({enter, Who}, #{door := open, inside := Inside} = State) -> State#{inside := [Who | Inside]};
happen(close, #{door := open} = State) -> State#{door := shut};
happen(lock, #{door := shut} = State) -> State#{door := locked};
happen(_, _) -> too_early.
