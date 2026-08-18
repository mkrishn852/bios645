/* jenner-check bundle: adapted from HW8_MKrishnamoorthy (1).sas
 * Original reads a per-student quiz-scoring extract via LIBNAME/INFILE
 * from a hardcoded student home path. All three PROC LOGISTIC calls below
 * (predicting whether a student answered a given question correctly from
 * their score on the remaining questions, with CLASS + PLOTS(ONLY)=EFFECT)
 * are copied unmodified; only the data source is a small, fully synthetic
 * inline sample with the same seven-column layout (student id, three
 * correct/incorrect indicators, three total-correct-on-others scores).
 * The original data is per-student quiz performance -- individual-level
 * institutional data -- so this bundle uses fabricated rows only, not any
 * real student's results. The fabricated x/y pairs were chosen to overlap
 * across outcome classes; an initial draft with more cleanly separated
 * groups tripped PROC LOGISTIC's quasi-complete-separation warning (a
 * correct statistical warning given that data, not a Jenner bug) on all
 * three models.
 */

DATA work.quiz;
	INPUT student q13_y q13_x q22_y q22_x q41_y q41_x;
	DATALINES;
1 1 9 1 9 1 4
2 1 9 1 4 1 5
3 0 2 0 8 0 3
4 1 3 0 5 0 1
5 1 7 1 5 1 5
6 0 3 1 6 0 9
7 0 3 0 7 1 9
8 0 3 0 3 1 5
9 0 2 1 2 0 1
10 1 8 0 5 1 5
11 1 6 1 8 1 2
12 1 3 1 9 0 3
13 1 5 0 5 0 3
14 1 8 0 8 0 1
15 0 6 1 2 0 7
16 1 3 1 4 1 5
17 0 7 1 8 1 2
18 1 5 1 7 1 8
19 1 9 0 4 0 3
20 0 6 0 5 0 3
;
RUN;

* Let's look at the data;
Title1 "Examine the data frequency and means";
PROC MEANS DATA=work.quiz;
RUN;

* Question 13 logistic regression with plot;
Title1 "Logistic Regression: whether or not the student answered question 13 correctly onto the total of other correct questions";
PROC LOGISTIC DATA=work.quiz DESCENDING PLOTS(ONLY)=EFFECT;
	CLASS q13_y;
	MODEL q13_y = q13_x;
RUN;

* Question 22 logistic regression with plot;
Title1 "Logistic Regression: whether or not the student answered question 22 correctly onto the total of other correct questions";
PROC LOGISTIC DATA=work.quiz DESCENDING PLOTS(ONLY)=EFFECT;
	CLASS q22_y;
	MODEL q22_y = q22_x;
RUN;

* Question 41 logistic regression with plot;
Title1 "Logistic Regression: whether or not the student answered question 41 correctly onto the total of other correct questions";
PROC LOGISTIC DATA=work.quiz DESCENDING PLOTS(ONLY)=EFFECT;
	CLASS q41_y;
	MODEL q41_y = q41_x;
RUN;
