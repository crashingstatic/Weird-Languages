-module(poison_job).
-export([run/3]).

%% {Verdicts, DeadLetters}: Scan's answers for all files that it can look at, and {File, Why} for the others.
