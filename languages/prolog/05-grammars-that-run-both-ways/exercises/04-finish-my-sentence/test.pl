:- use_module(exercise(05/04)).

question("What does copy photo to home mean?", phrase(command(C), [copy, photo, to, home]),
         set(C, [copy(photo, home)])).
question("Can you copy a folder?", phrase(command(_), [copy, home, to, backup]), no).
question("What does list folder backup mean?", phrase(command(C), [list, folder, backup]),
         set(C, [list(backup)])).
question("What can come after delete?", next_word([delete], W), set(W, [notes, photo, report])).
question("What can come first?", next_word([], W), set(W, [copy, move, delete, list])).
question("What can come after copy notes?", next_word([copy, notes], W), set(W, [to])).
question("What can come after copy to?", next_word([copy, to], _), no).
question("Can anything come after delete notes?", next_word([delete, notes], _), no).
question("Which commands begin with move photo?", finished([move, photo], C),
         set(C, [move(photo, home), move(photo, backup)])).
question("Which command is delete photo?", finished([delete, photo], C), set(C, [delete(photo)])).
