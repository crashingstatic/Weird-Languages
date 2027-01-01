-module(first_and_rest).
-export([squeeze/1]).

%% Of equal neighbors, only one stays. Replace each ?___.
squeeze(?___) -> ?___;
squeeze(?___) -> ?___;
squeeze([]) -> [].
