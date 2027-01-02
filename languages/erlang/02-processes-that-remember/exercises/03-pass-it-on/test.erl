-module(test).
-export([questions/0]).
-import(pass_it_on, [cat/1, bob/1, ask/2]).
-import(lab, [at_once/1, frozen/2, within/2, wait_until/1]).

questions() -> [
    {"Asking Cat", fun() -> ask(cat(#{dune => "Shelf 3"}), dune) end, "Shelf 3"},
    {"Asking Bob what he knows", fun() -> ask(bob(cat(#{})), hours) end, "9 to 5"},
    {"Asking Bob what only Cat knows",
     fun() -> Bob = bob(cat(#{dune => "Shelf 3"})), within(1000, fun() -> ask(Bob, dune) end) end, "Shelf 3"},
    {"Three people at once",
     fun() ->
         Bob = bob(cat(#{dune => "Shelf 3", emma => "Shelf 8"})),
         within(1000, fun() -> at_once([fun() -> ask(Bob, Q) end || Q <- [dune, hours, emma]]) end)
     end, ["Shelf 3", "9 to 5", "Shelf 8"]},
    {"Cat takes long. Is somebody at the desk?",
     fun() ->
         Cat = cat(#{dune => "Shelf 3"}), Bob = bob(Cat),
         frozen(Cat, fun() ->
             someone(fun() -> ask(Bob, dune) end),
             within(1000, fun() -> ask(Bob, hours) end)
         end)
     end, "9 to 5"},
    {"Bob goes home while Cat is still searching",
     fun() ->
         Cat = cat(#{dune => "Shelf 3"}), Bob = bob(Cat),
         within(1000, fun() -> goes_home_after_the_question(Bob, Cat, fun() -> ask(Bob, dune) end) end)
     end, "Shelf 3"}
].

%% Somebody else does this, and now waits for an answer.
someone(Fun) ->
    Pid = spawn(Fun),
    wait_until(fun() -> waits(Pid) end).
waits(Pid) -> process_info(Pid, status) =:= {status, waiting}.

%% Cat only begins once Bob has passed the question on. From then on, Bob does nothing any more.
goes_home_after_the_question(Bob, Cat, Ask) ->
    erlang:suspend_process(Cat),
    Asked = spawn_monitor(fun() -> exit({heard, Ask()}) end),
    wait_until(fun() -> process_info(Cat, message_queue_len) =:= {message_queue_len, 1} end),
    erlang:suspend_process(Bob),
    erlang:resume_process(Cat),
    {_, Ref} = Asked,
    receive {'DOWN', Ref, _, _, {heard, Answer}} -> Answer end.
