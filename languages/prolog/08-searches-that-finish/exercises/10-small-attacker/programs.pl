:- module(programs, [asks/4, answers/3]).
% How Alice checks that it's Bob, and how she proves to Bob that she's Alice.
% The secrets are the key k(alice, bob), and the numbers n(na, Run).

% asks(Login, Number, Partner, Steps): Alice sends the Number, and wants it back in a box.
asks(simple, Number, Partner,
     [send(pair(alice, Number)), recv(enc(Number, k(alice, Partner)))]).
% This time, the box also says who has locked it.
asks(named, Number, Partner,
     [send(pair(alice, Number)), recv(enc(pair(Number, Partner), k(alice, Partner)))]).

% answers(Login, Partner, Steps): Partner sends a number, and Alice sends it back in a box.
answers(simple, Partner,
        [recv(pair(Partner, Number)), send(enc(Number, k(alice, Partner)))]).
answers(named, Partner,
        [recv(pair(Partner, Number)), send(enc(pair(Number, alice), k(alice, Partner)))]).
