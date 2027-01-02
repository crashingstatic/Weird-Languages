-module(pass_it_on).
-export([cat/1, bob/1, ask/2]).

cat(Answers) -> spawn(fun() -> cat_loop(Answers) end).
bob(Cat) -> spawn(fun() -> bob_loop(Cat) end).

%% Asks Bob or Cat, and waits for the answer. It doesn't matter who it comes from.
ask(Person, Question) ->
    Person ! {self(), Question},
    receive {answer, Answer} -> Answer end.

%% Bob answers what he knows. Everything else goes to Cat as it is, with the address of whoever asked.
bob_loop(Cat) ->
    receive
        {Asker, hours} -> Asker ! {answer, "9 to 5"};
        Question -> Cat ! Question
    end,
    bob_loop(Cat).

%% Cat answers everything.
cat_loop(Answers) ->
    receive
        {Asker, Question} -> Asker ! {answer, map_get(Question, Answers)}
    end,
    cat_loop(Answers).
