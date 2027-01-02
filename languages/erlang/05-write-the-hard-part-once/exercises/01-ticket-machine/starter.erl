-module(ticket_machine).
-export([start/0, ask/2]).

%% ---------------------------------------- for any server. This half is complete.

start() -> spawn(fun() -> loop(new()) end).

ask(Server, Question) ->
    Ref = make_ref(),
    Server ! {self(), Ref, Question},
    receive {Ref, Answer} -> Answer end.

loop(State) ->
    receive
        {Who, Ref, Question} ->
            {Answer, NewState} = handle(Question, State),
            Who ! {Ref, Answer},
            loop(NewState)
    end.

%% ---------------------------------------- only for this one. Replace each ?___, and add clauses if you like.

%% What a new machine remembers.
new() -> ?___.

%% {Answer, NewState}
handle(take, ?___) -> ?___;
handle({give_back, N}, ?___) -> ?___.
