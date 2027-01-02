-module(wrap_anything).
-export([counted/1, undoable/1]).

%% A server that also knows how many questions it has been asked. Replace each ?___.
counted({State, Handle}) ->
    {?___,
     fun (calls, ?___) -> ?___;
         (Question, ?___) -> ?___
     end}.

%% A server that can take back what the last questions have changed.
undoable({State, Handle}) ->
    {?___,
     fun (undo, ?___) -> ?___;
         (Question, ?___) -> ?___
     end}.
