% Notes and coins: a small service. One request per line, words separated by spaces:
%   login NAME PASSWORD    read ID    write ID READERS TEXT    pay NAME COINS COMMENT
%   find CONDITION         block NAME (root only)              rights NAME
:- module(server, [start/0, answer/3, balance/2, total/1]).
:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).

:- dynamic account/3, note/4, blocked/1.

start :-
    retractall(account(_, _, _)), retractall(note(_, _, _, _)), retractall(blocked(_)),
    forall(member(A, [account(ann, tulip, 50), account(bob, rose, 20), account(root, orchid, 1000)]), assertz(A)),
    assertz(note(1, ann, [], "the key is under the mat")),
    assertz(note(2, bob, [ann], "lunch at one")).

balance(Name, Coins) :- account(Name, _, Coins).
total(Sum) :- findall(C, account(_, _, C), Cs), sum_list(Cs, Sum).

%% answer(+Client, +Line, -Answer): Client is who this connection has logged in as, or nobody.
answer(Client, Line, Answer) :-
    (   request(Line, Request), do(Request, Client, Found) -> Answer = Found ; Answer = no ).

%% Payments have a comment at the end. In all others, each word is a term.
request(Line, pay(To, Coins)) :-
    string_codes(Line, Codes),
    phrase(("pay ", word(To), " ", number_of_coins(Coins), remainder(_Comment)), Codes).
request(Line, Request) :-
    split_string(Line, " ", " ", [Command | Words]),
    atom_string(Name, Command), Name \== pay,
    maplist([W, T]>>term_string(T, W), Words, Terms),
    Request =.. [Name | Terms].

word(Word) --> nonblanks(Codes), { atom_codes(Word, Codes) }.
number_of_coins(N) --> digits_of(Ds), { Ds = [_ | _], number_codes(N, Ds) }.
digits_of([D | Ds]) --> [D], { code_type(D, digit) }, digits_of(Ds).
digits_of([]) --> [].

do(login(Name, Password), _, welcome(Name)) :- account(Name, Password, _), \+ blocked(Name).
do(block(Name), root, ok) :- assertz(blocked(Name)).
do(rights(Name), _, Rights) :- rights(Name, Rights).
do(read(Id), Client, Text) :- note(Id, Owner, Readers, Text), may_read(Client, Owner, Readers).
do(write(Id, Readers, Text), Client, ok) :-
    Client \== nobody, \+ note(Id, _, _, _), assertz(note(Id, Client, Readers, Text)).
do(find(Condition), Client, Ids) :-
    harmless(Condition),
    findall(Id, (note(Id, Owner, Readers, Text), may_read(Client, Owner, Readers), call(Condition, Text)), Ids).
do(pay(To, Coins), Client, paid(To, Coins)) :-
    account(Client, Password, Has), \+ blocked(Client),
    Coins #> 0, Coins #=< Has,
    Left is Has - Coins,
    retract(account(Client, Password, Has)), assertz(account(Client, Password, Left)),
    retract(account(To, P, Had)), Now is Had + Coins, assertz(account(To, P, Now)).

%% Conditions on a text, such as: find sub_string("lunch")... nothing that could do any harm.
harmless(Condition) :- \+ (sub_term(T, Condition), nonvar(T), functor(T, F, _), memberchk(F, [shell, assertz, retract, halt, open])).

may_read(Client, Client, _).
may_read(Client, _, Readers) :- memberchk(Client, Readers).
may_read(Client, _, _) :- rights(Client, all).

rights(Name, none) :- blocked(Name), !.
rights(root, all) :- !.
rights(_, own).
