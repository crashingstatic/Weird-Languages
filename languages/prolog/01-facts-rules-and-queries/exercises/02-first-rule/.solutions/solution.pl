:- module(a01_first_rule, [teaches_student/2, needs/2]).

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

% `Course` never appears in the answer. It only ties the two conditions together.
teaches_student(Teacher, Student) :- teaches(Teacher, Course), takes(Student, Course).

needs(Student, Book) :- takes(Student, Course), book(Course, Book).
