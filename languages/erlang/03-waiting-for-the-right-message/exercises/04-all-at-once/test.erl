-module(test).
-export([questions/0]).
-import(all_at_once, [all/1]).
-import(lab, [gate/0, open/1, wait/1, within/2]).

questions() -> [
    {"Three parts",
     fun() -> all([fun() -> prices end, fun() -> reviews end, fun() -> weather end]) end,
     [prices, reviews, weather]},
    {"An empty page", fun() -> all([]) end, []},
    {"The first part is ready after the second",
     fun() ->
         G = gate(),
         within(1000, fun() -> all([fun() -> wait(G), slow end, fun() -> open(G), quick end]) end)
     end,
     [slow, quick]},
    {"Two parts that are the same",
     fun() -> all([fun() -> 5 end, fun() -> 7 end, fun() -> 5 end]) end, [5, 7, 5]},
    {"There's other mail. Is it still there afterward?",
     fun() ->
         self() ! {letter, bob}, self() ! {self(), 42},
         Page = all([fun() -> prices end, fun() -> reviews end]),
         {Page, still_in_the_mailbox()}
     end, {[prices, reviews], [{letter, bob}, {'my own pid', 42}]}},
    {"200 parts, and nobody is finished before all have begun",
     fun() ->
         Begun = meeting(200),
         within(2000, fun() -> all([fun() -> wait(Begun) end || _ <- lists:seq(1, 200)]), ready end)
     end, ready},
    {"A part that has parts of its own",
     fun() -> all([fun() -> all([fun() -> 1 end, fun() -> 2 end]) end, fun() -> 3 end]) end, [[1, 2], 3]}
].

%% A gate that opens when this many are waiting.
meeting(N) ->
    spawn(fun() ->
        Waiting = [receive {wait, Pid, Ref} -> {Pid, Ref} end || _ <- lists:seq(1, N)],
        [Pid ! {Ref, go} || {Pid, Ref} <- Waiting],
        receive never -> ok end
    end).

still_in_the_mailbox() ->
    Me = self(),
    {messages, Messages} = process_info(Me, messages),
    [case Message of {Me, X} -> {'my own pid', X}; _ -> Message end || Message <- Messages].
