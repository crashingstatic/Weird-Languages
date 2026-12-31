:- module(a05_two_readings, [checker//1, fetcher//1, disagreement/3]).
:- use_module(exercise(04/08)).

name(good) --> [good].
name(evil) --> [evil].

token --> name(_).
token --> [@].
token --> [#].
token --> [/].

anything --> [].
anything --> token, anything.

checker(Host) --> user, name(Host), after_host.

user --> [].
user --> name(_), [@].

after_host --> [].
after_host --> [/], anything.
after_host --> [#], anything.

fetcher(Host) --> login, name(Host), path.

login --> [].
login --> no_slash, [@].

no_slash --> [].
no_slash --> name(_), no_slash.
no_slash --> [@], no_slash.
no_slash --> [#], no_slash.

path --> [].
path --> [/], anything.

% One address, read twice. Since the length is known first, both readers only fill in a list
% that's there already.
disagreement(Checked, Fetched, Address) :-
    dif(Checked, Fetched),
    shortest(Address, ( phrase(checker(Checked), Address), phrase(fetcher(Fetched), Address) )).
