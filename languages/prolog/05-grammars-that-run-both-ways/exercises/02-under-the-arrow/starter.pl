:- module(a05_under_the_arrow, [animal/2, animals/2, sentence/2]).

% animal --> [the, cat].
animal([the, cat|Rest], Rest).
% animal --> [the, dog].
animal(___, ___).

% animals --> animal.
animals(Words, Rest) :- ___.
% animals --> animal, [and], animals.
animals(Words, Rest) :- animal(Words, Words1), ___.

% sentence --> animals, [sleep].
sentence(Words, Rest) :- ___.
