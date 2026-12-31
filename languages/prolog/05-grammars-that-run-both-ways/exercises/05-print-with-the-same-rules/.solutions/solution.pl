:- module(a05_print_with_the_same_rules, [query//1]).

:- portray_text(true), set_portray_text(min_length, 1).

% Every rule says in its head what the meaning looks like, so each step is limited by the text or
% by the meaning, whichever is known.

% query(?Pairs): Name=Value, with & between two pairs
query([Name=Value|Pairs]) --> plain(Name), "=", plain(Value), more(Pairs).

more([]) --> [].
more([Pair|Pairs]) --> "&", query([Pair|Pairs]).

% plain(?Codes): text without & and =
plain([]) --> [].
plain([C|Cs]) --> [C], { dif(C, 0'&), dif(C, 0'=) }, plain(Cs).
