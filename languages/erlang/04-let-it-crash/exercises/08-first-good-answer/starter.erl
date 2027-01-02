-module(first_good_answer).
-export([first/1]).

%% first(Funs): {ok, Value} from the first one that returns something, or nobody, if they've all crashed.
