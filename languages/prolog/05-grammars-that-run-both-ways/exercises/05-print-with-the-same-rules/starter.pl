:- module(a05_print_with_the_same_rules, [query//1]).

:- portray_text(true), set_portray_text(min_length, 1).

% query(?Pairs): Name=Value, with & between two pairs
query(_Pairs) --> { ___ }.
