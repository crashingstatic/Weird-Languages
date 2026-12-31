:- module(capstone_examples, [example/2]).
% The files in protocols/, read with your milestone 1. For example, example(ns, Protocol).

:- use_module(library(readutil), [read_file_to_codes/3]).
:- use_module(exercise(capstone/1)).

:- prolog_load_context(directory, Here), assertz(here(Here)).
:- dynamic here/1.

example(Name, Protocol) :-
    here(Here), atomic_list_concat([Here, '/protocols/', Name, '.txt'], File),
    read_file_to_codes(File, Text, []),
    once(load(Text, ok(Protocol))).
