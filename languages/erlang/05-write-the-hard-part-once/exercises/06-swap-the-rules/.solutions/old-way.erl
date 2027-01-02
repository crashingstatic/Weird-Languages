-module(swap_the_rules).
-export([start/2, ask/2, swap/3]).

%% Each version of the program is a process of its own.
start(State, Handle) -> back_to_before:start(State, with_goodbye(Handle)).

ask(Server, Question) -> back_to_before:ask(Server, {ask, Question}).

%% Save the state, start the new version with it, and stop the old one.
swap(Server, Handle, Convert) ->
    New = start(Convert(back_to_before:ask(Server, save)), Handle),
    exit(Server, shutdown),
    New.

with_goodbye(Handle) ->
    fun (save, State) -> {State, State};
        ({ask, Question}, State) -> Handle(Question, State)
    end.
