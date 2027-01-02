:- use_module(exercise(01/02)).

question("Does Grace teach Lee?", teaches_student(grace, lee), yes).
question("Does Ada teach Lee?", teaches_student(ada, lee), no).
question("Who teaches Kim?", teaches_student(Teacher, kim), set(Teacher, [ada, alan, grace])).
question("Whom does Grace teach?", teaches_student(grace, Student), set(Student, [kim, lee])).
question("Which books does Kim need?", needs(kim, Book),
         set(Book, ['Laws of Thought', 'TCP/IP Illustrated'])).
question("Who needs The Dragon Book?", needs(Student, 'The Dragon Book'), set(Student, [lee])).
question("Does Sam need a book?", needs(sam, _), no).
question("Who uses a book that they wrote themselves?", own_book(Teacher), set(Teacher, [ada])).
