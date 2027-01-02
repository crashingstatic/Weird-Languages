-module(same_bug).
-export([bug/1, groups/1]).

%% bug({Reason, Stack}): the same term for the same bug, and another term for another bug.

%% groups(Reports): lists of reports with the same bug, the longest first.
