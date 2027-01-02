-module(pass_it_on).
-export([cat/1, bob/1, ask/2]).

cat(Answers) -> spawn(fun() -> cat_loop(Answers) end).
bob(Cat) -> spawn(fun() -> bob_loop(Cat) end).

%% Asks Bob or Cat, and waits for the answer. Replace each ?___.
ask(Person, Question) ->
    Person ! ?___,
    receive ?___ -> Answer end.

%% Bob answers what he knows.
bob_loop(Cat) ->
    receive
        {?___, hours} -> ?___;
        ?___ -> ?___
    end,
    bob_loop(Cat).

%% Cat answers everything.
cat_loop(Answers) ->
    receive
        {?___, Question} -> ?___ ! {answer, map_get(Question, Answers)}
    end,
    cat_loop(Answers).
