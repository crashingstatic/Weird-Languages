-module(monkey).
-export([test/1]).

%% holds, or {broken, Step}: the first step at which a kill breaks the promise. 0 if it's broken anyway.
