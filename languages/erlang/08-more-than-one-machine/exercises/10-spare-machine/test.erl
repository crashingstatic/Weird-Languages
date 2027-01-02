-module(test).
-export([questions/0]).
-import(spare_machine, [main/0, spare/0, handle/3]).

questions() -> [
    {"Ann posts two lines, and Bob asks for the log",
     fun() -> chat([{main, post(ann, 1, "hi")}, {main, post(ann, 2, "anyone?")}, {main, log(bob, 1)}]) end,
     [{ann, {done, 1}}, {ann, {done, 2}}, {bob, {log, 1, ["hi", "anyone?"]}}]},
    {"Main burns down, and spare takes over",
     fun() -> chat([{main, post(ann, 1, "hi")}, main_burns_down, {spare, take_over}, {spare, log(bob, 1)}, {spare, post(bob, 2, "yes")},
                    {spare, log(ann, 2)}]) end,
     [{ann, {done, 1}}, {bob, {log, 1, ["hi"]}}, {bob, {done, 2}}, {ann, {log, 2, ["hi", "yes"]}}]},
    {"Ann hears nothing, and posts her line again. Then it's all over for main, and she asks spare once more",
     fun() -> chat([cut, {main, post(ann, 1, "hi")}, connected, {main, post(ann, 1, "hi")}, main_burns_down, {spare, take_over},
                    {spare, post(ann, 1, "hi")}, {spare, log(ann, 2)}]) end,
     [{ann, {done, 1}}, {ann, {log, 2, ["hi"]}}]},
    {"Spare has burned down. What does main answer?",
     fun() -> chat([cut, {main, post(ann, 1, "hi")}, {main, log(bob, 1)}]) end, []},
    {"Nobody takes over. Ann posts, and asks for the log when it's done",
     fun() -> bad_network:find(system([{main, post(ann, 1, "hi")}])) end, holds},
    {"Ann posts, somebody tells spare to take over, and Ann tries both",
     fun() -> bad_network:find(system([{main, post(ann, 1, "hi")}, {spare, post(ann, 1, "hi")}, {spare, take_over}])) end, holds},
    {"Ann talks to main, and Bob to spare, which takes over",
     fun() -> bad_network:find(system([{main, post(ann, 1, "hi")}, {spare, post(bob, 1, "yo")}, {spare, take_over}])) end, holds},
    {"Bob posts to main, and asks it for the log. Ann posts to spare, which takes over",
     fun() -> bad_network:find(system([{main, post(bob, 1, "yo")}, {main, log(bob, {after_done, []})},
                                       {spare, post(ann, 1, "hi")}, {spare, take_over}])) end, holds},
    {"Both post to both",
     fun() -> bad_network:find(system([{M, Post} || M <- [main, spare], Post <- [post(ann, 1, "hi"), post(bob, 1, "yo")]] ++ [{spare, take_over}])) end, holds}
].

post(Client, Id, Line) -> {post, Client, Id, Line}.
log(Client, Id) -> {log, Client, Id}.

%% A network that works, except when it's cut. Each message gets there before the next client says something.
%% Returns what the clients hear. The same answer more than once counts as one.
chat(Events) -> lists:uniq(chat(Events, #{main => main(), spare => spare()}, connected)).

chat([], _, _) -> [];
chat([main_burns_down | Events], Nodes, _) -> chat(Events, Nodes, cut);
chat([Line | Events], Nodes, _) when Line =:= cut; Line =:= connected -> chat(Events, Nodes, Line);
chat([{To, Message} | Events], Nodes, Line) ->
    #{To := State} = Nodes,
    {Sent, NewState} = handle(To, Message, State),
    {Between, ToClients} = lists:partition(fun({Name, _}) -> is_map_key(Name, Nodes) end, Sent),
    Arrive = case Line of connected -> Between; cut -> [] end,
    ToClients ++ chat(Arrive ++ Events, Nodes#{To := NewState}, Line).

%% Both machines, and two clients. When a client hears that a line is done, it asks both machines for the log. The
%% Id of this question says which lines were done by then, so it's clear what has to be in the answer.
system(Sent) ->
    #{nodes => #{main => main(), spare => spare(), ann => nobody_said_anything(), bob => nobody_said_anything()},
      sent => Sent,
      handle => fun
          (Client, Message, State) when Client =:= ann; Client =:= bob -> client(Client, Message, State);
          (Machine, Message, State) -> handle(Machine, Message, State)
      end,
      promise => fun(#{ann := #{logs := Logs1}, bob := #{logs := Logs2}}) ->
          Logs = Logs1 ++ Logs2,
          lists:all(fun({Done, Lines}) -> Done -- Lines =:= [] andalso Lines =:= lists:uniq(Lines) end, Logs) andalso
              lists:all(fun({A, B}) -> lists:prefix(A, B) orelse lists:prefix(B, A) end, [{A, B} || {_, A} <- Logs, {_, B} <- Logs])
      end}.

nobody_said_anything() -> #{logs => []}.

client(Me, {done, 1}, S) ->
    Line = #{ann => "hi", bob => "yo"},
    Question = log(Me, {after_done, [maps:get(Me, Line)]}),
    {[{main, Question}, {spare, Question}], S};
client(_, {log, {after_done, Done}, Lines}, #{logs := Logs} = S) -> {[], S#{logs := lists:usort([{Done, Lines} | Logs])}}.
