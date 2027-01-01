-module(target).
%% A tiny program for platform.erl to watch.
-export([parse/1]).

parse(<<"A", R/binary>>) -> a(R);
parse(<<"B", R/binary>>) -> b(R);
parse(_) -> none.

a(<<"!", _/binary>>) -> deep();
a(_) -> shallow.

b(_) -> shallow.

deep() -> found.
