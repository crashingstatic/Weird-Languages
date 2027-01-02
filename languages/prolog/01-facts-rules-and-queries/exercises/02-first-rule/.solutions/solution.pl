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

% `Course` never appears in the answer. It only ties the two conditions together.
teaches_student(Teacher, Student) :- teaches(Teacher, Course), takes(Student, Course).

needs(Student, Book) :- takes(Student, Course), book(Course, Book).

% Alan wrote a book that the school uses, and he teaches a course. But not that course. Each of the
% three conditions shares a variable with both of the others.
own_book(Teacher) :- teaches(Teacher, Course), book(Course, Book), wrote(Teacher, Book).
