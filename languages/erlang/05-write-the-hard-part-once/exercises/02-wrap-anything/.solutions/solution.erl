-module(wrap_anything).
-export([counted/1, undoable/1]).

%% The new state has the old one inside. Only the server itself ever looks into that.
counted({State, Handle}) ->
    {{0, State},
     fun (calls, {N, Inside}) -> {N, {N, Inside}};
         (Question, {N, Inside}) ->
             {Answer, NewInside} = Handle(Question, Inside),
             {Answer, {N + 1, NewInside}}
     end}.

%% The states from before, newest first. If the state is the same as before, there's nothing to take back.
undoable({State, Handle}) ->
    {{State, []},
     fun (undo, {Now, []}) -> {ok, {Now, []}};
         (undo, {_, [Last | Before]}) -> {ok, {Last, Before}};
         (Question, {Now, Before}) ->
             case Handle(Question, Now) of
                 {Answer, Now} -> {Answer, {Now, Before}};
                 {Answer, New} -> {Answer, {New, [Now | Before]}}
             end
     end}.
