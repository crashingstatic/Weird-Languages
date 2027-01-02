-module(test).
-export([questions/0]).
-import(late_answer, [start/1, ask/3]).
-import(lab, [gate/0, open/1, wait/1, at_once/1]).

questions() -> [
    {"In time",
     fun() -> S = start(fun(tea) -> 3; (piano) -> 4000 end), {ask(S, tea, 2000), ask(S, piano, 2000)} end,
     {{ok, 3}, {ok, 4000}}},
    {"An answer that never comes",
     fun() -> S = start(fun(tea) -> wait(gate()) end), ask(S, tea, 50) end, too_late},
    {"The price of the tea comes while you wait for that of the piano",
     fun() ->
         G = gate(),
         S = start(fun(tea) -> wait(G), 3; (piano) -> 4000 end),
         too_late = ask(S, tea, 50),
         open(G),
         ask(S, piano, 4000)
     end, {ok, 4000}},
    {"Three people ask at the same time",
     fun() -> S = start(fun(N) -> N * 2 end), at_once([fun() -> ask(S, N, 4000) end || N <- [1, 2, 3]]) end,
     [{ok, 2}, {ok, 4}, {ok, 6}]},
    {"20 answers are late, and then they all come. What's in your mailbox?",
     fun() ->
         G = gate(),
         S = start(fun(stop) -> stopped; (_) -> wait(G) end),
         [too_late = ask(S, N, 5) || N <- lists:seq(1, 20)],
         open(G),
         has_answered_everything(S),
         length(still_in_the_mailbox())
     end, 0},
    {"There's other mail. Is it still there afterward?",
     fun() ->
         G = gate(),
         S = start(fun(stop) -> stopped; (_) -> wait(G) end),
         self() ! {answer, bob},
         too_late = ask(S, tea, 50),
         open(G),
         has_answered_everything(S),
         still_in_the_mailbox()
     end, [{answer, bob}]}
].

%% Returns when the server has worked through everything that it was asked before.
has_answered_everything(Server) ->
    [{ok, stopped}] = at_once([fun() -> ask(Server, stop, 4000) end]),
    timer:sleep(50).

still_in_the_mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.
