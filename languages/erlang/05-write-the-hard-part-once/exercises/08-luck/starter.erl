-module(luck).
-export([fails/2, calls/3, find/3]).

%% fails(Server, Calls): {Reason, Stack} if one of these questions crashes the server, or else no.

%% calls(Run, Choices, Length): the questions of run number Run.

%% find(Server, Choices, Runs): {Run, Calls} of the first run that crashes, or none. A run has 40 questions.
