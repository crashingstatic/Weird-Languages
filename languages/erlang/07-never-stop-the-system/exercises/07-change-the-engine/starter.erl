-module(change_the_engine).
-export([upgrade/3]).

%% Brings these servers to the new version of their module, which Load() loads. Returns the servers, in the
%% same order. Nobody notices, except that they get the new version's answers.
upgrade(_Module, _Servers, _Load) -> ?___.
