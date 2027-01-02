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

% The line is what was typed, then Word, then something. The grammar fills in the something.
next_word(Start, Word) :- joined(Start, [Word|_], Line), phrase(command(_), Line).

finished(Start, Command) :- joined(Start, _, Line), phrase(command(Command), Line).
