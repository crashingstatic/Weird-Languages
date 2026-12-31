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

% TASK: Teacher teaches Student if Teacher teaches a course, and Student takes that course.
teaches_student(Teacher, Student) :- teaches(Teacher, Course), ___.

% TASK: Student needs Book if ... This time, write both conditions.
needs(Student, Book) :- ___.
