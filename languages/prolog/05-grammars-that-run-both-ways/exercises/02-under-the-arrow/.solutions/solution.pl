:- module(a05_under_the_arrow, [animal/2, animals/2, sentence/2]).

% This is the list with a hole from 03/07. A rule describes the piece between its two arguments, and
% two rules are joined as `followed_by` joins two queues. Nothing gets copied, and that's why
% grammars are fast. Haskell's parser has the same two texts, but one goes in and the other comes
% out.

% animal --> [the, cat].
animal([the, cat|Rest], Rest).
% animal --> [the, dog].
animal([the, dog|Rest], Rest).

% animals --> animal.
animals(Words, Rest) :- animal(Words, Rest).
% animals --> animal, [and], animals.
animals(Words, Rest) :- animal(Words, Words1), Words1 = [and|Words2], animals(Words2, Rest).

% sentence --> animals, [sleep].
sentence(Words, Rest) :- animals(Words, Words1), Words1 = [sleep|Rest].
