:- module(a05_print_with_the_same_rules, [query//1]).

:- portray_text(true), set_portray_text(min_length, 1).

% The old way: read the parts, and build the result from them at the end.
query(Pairs) --> pair(Pair), more(More), { Pairs = [Pair|More] }.

more(Pairs) --> "&", query(Pairs).
more([]) --> [].

pair(Pair) --> plain(Name), "=", plain(Value), { Pair = (Name=Value) }.

plain([C|Cs]) --> [C], { C \== 0'&, C \== 0'= }, plain(Cs).
plain([]) --> [].
