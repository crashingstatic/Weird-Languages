:- module(a05_finish_my_sentence, [command//1, next_word/2, finished/2]).
:- use_module(exercise(03/02)).

file(notes).    file(photo).    file(report).
folder(home).   folder(backup).

command(copy(File, Folder)) --> [copy], a_file(File), [to], a_folder(Folder).
command(move(File, Folder)) --> [move], a_file(File), [to], a_folder(Folder).
command(delete(File)) --> [delete], a_file(File).
command(list(Folder)) --> [list, folder], a_folder(Folder).

a_file(File) --> [File], { file(File) }.

a_folder(Folder) --> [Folder], { folder(Folder) }.

% The old way: try each word that could come next, and parse the line.
next_word(Start, Word) :- known(Word), joined(Start, [Word], Line), phrase(command(_), Line).

known(Word) :- member(Word, [copy, move, delete, list, folder, to]) ; file(Word) ; folder(Word).

finished(Start, Command) :-
    (   phrase(command(Command), Start)
    ;   known(Word), joined(Start, [Word], Line), phrase(command(Command), Line) ).
