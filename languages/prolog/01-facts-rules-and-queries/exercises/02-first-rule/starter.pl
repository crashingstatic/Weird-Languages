:- module(a01_first_rule, [teaches_student/2, needs/2, own_book/1]).

teaches(ada, logic).
teaches(grace, compilers).
teaches(grace, networks).
teaches(alan, logic).

takes(kim, logic).
takes(kim, networks).
takes(lee, compilers).
takes(sam, chess).

book(logic, 'Laws of Thought').
book(compilers, 'The Dragon Book').
book(networks, 'TCP/IP Illustrated').

wrote(ada, 'Laws of Thought').
wrote(alan, 'The Dragon Book').

% Teacher has Student in a class.
teaches_student(Teacher, Student) :- ___.

% Student has to buy Book.
needs(Student, Book) :- ___.

% Teacher uses a book in class that they wrote themselves.
own_book(Teacher) :- ___.
