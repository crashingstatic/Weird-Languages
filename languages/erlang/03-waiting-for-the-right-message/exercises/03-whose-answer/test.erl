-module(test).
-export([questions/0]).
-import(whose_answer, [ask/2, answer/1]).

questions() -> [
    {"One question", fun() -> S = service([{first, 12}]), answer(ask(S, paris)) end, 12},
    {"Two cities, and the second answer comes first",
     fun() ->
         S = service([{second, 25}, {first, 12}]),
         Paris = ask(S, paris),
         Rome = ask(S, rome),
         {answer(Paris), answer(Rome)}
     end, {12, 25}},
    {"Paris twice. Both answers are there, and the later one came first",
     fun() ->
         S = service([{second, 15}, {first, 12}]),
         Now = ask(S, paris),
         Later = ask(S, paris),
         {answer(Now), answer(Later)}
     end, {12, 15}},
    {"Paris twice. The answers come in order, and are wanted the other way around",
     fun() ->
         S = service([{first, 12}, {second, 15}]),
         Now = ask(S, paris),
         Later = ask(S, paris),
         {answer(Later), answer(Now)}
     end, {15, 12}},
    {"There's something else in the mailbox that looks like an answer",
     fun() ->
         self() ! {paris, 99},
         S = service([{first, 12}]),
         {answer(ask(S, paris)), still_in_the_mailbox()}
     end, {12, [{paris, 99}]}},
    {"The same question to two services",
     fun() ->
         {One, Two} = {service([{first, 12}]), service([{first, 13}])},
         A = ask(One, paris),
         B = ask(Two, paris),
         {answer(B), answer(A)}
     end, {13, 12}}
].

%% A weather service that waits until all questions are there, and then answers them in this order.
service(Answers) ->
    spawn(fun() ->
        Questions = [receive {Asker, Label, _City} -> {Asker, Label} end || _ <- Answers],
        [begin
             {Asker, Label} = lists:nth(case Which of first -> 1; second -> 2 end, Questions),
             Asker ! {Label, Degrees}
         end || {Which, Degrees} <- Answers]
    end).

still_in_the_mailbox() -> {messages, Messages} = process_info(self(), messages), Messages.
