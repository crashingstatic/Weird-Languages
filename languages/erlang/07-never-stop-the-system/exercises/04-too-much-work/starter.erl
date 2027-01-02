-module(too_much_work).
-export([pipeline/2]).

%% Takes each item from Next() through all stages, and returns what comes out of the last one, in order.
%% The stages work at the same time, and only a few items are on their way at any moment.
pipeline(_Next, _Stages) -> ?___.
