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

% The old way: a list of tricks that others have used. Try each one.
trick([good, @, evil]).
trick([evil, @, good]).
trick([good, /, evil]).
trick([good, /, @, evil]).

disagreement(Checked, Fetched, Address) :-
    trick(Address), phrase(checker(Checked), Address), phrase(fetcher(Fetched), Address),
    dif(Checked, Fetched).
