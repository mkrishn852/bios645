/* jenner-check bundle: adapted from HW6_MKrishnamoorthy.sas
 * Original reads a Swiss-canton fertility/socioeconomic extract via
 * LIBNAME/INFILE from a hardcoded student home path, and uses
 * VALIDVARNAME=ANY with a RENAME to give one variable a name literal
 * ('infant.mortality'n) containing a period. The scatterplots, both
 * multiple regressions (with and without an interaction term), and the
 * PROC GLM with CLASS/LSMEANS/SLICE are copied unmodified in structure;
 * only the data source is a small inline sample with the same seven-column
 * layout (municipality, fertility, agriculture, examination, education,
 * catholic, infant mortality), constructed as a balanced 2x2 design (low/
 * high education x low/high catholic share, 7 municipalities per cell).
 * One deliberate adaptation: the GLM's CLASS variables are education_grp /
 * catholic_grp, a 2-level split of education and catholic (the mock
 * sample is too small for one cell per exact value, which produced empty
 * cells / an unreliable near-perfect fit); education and catholic
 * themselves stay continuous everywhere else, exactly as in the original.
 */

options validvarname=any;
data work.fertility;
	rename imortality = 'infant.mortality'n;
	input municipality $ fertility agriculture examination education catholic imortality;
	keep fertility agriculture examination education catholic imortality;
	datalines;
Courtelary 80.3 37.9 6 9 27.57 11.9
Delemont 72.0 67.8 11 9 17.53 11.4
FranchesMnt 75.8 47.0 6 5 8.12 23.9
Moutier 77.7 48.8 6 7 18.84 19.9
Neuveville 71.6 64.8 14 7 2.78 17.4
Porrentruy 77.4 54.6 8 8 16.91 20.0
Broye 65.2 56.3 23 9 4.18 11.7
Glane 73.4 42.0 19 10 83.63 16.5
Gruyere 76.2 29.2 23 6 78.23 15.5
Sarine 82.4 31.7 7 9 80.33 12.7
Veveyse 76.4 43.4 6 9 40.49 26.0
Aigle 74.3 35.3 20 9 53.47 20.0
Aubonne 75.7 42.5 26 5 95.18 11.8
Avenches 66.7 72.6 31 8 74.65 17.8
Cossonay 71.9 41.8 10 23 2.12 20.5
Echallens 79.7 22.5 12 18 22.63 17.1
Grandson 62.0 41.1 22 27 3.72 15.2
Lausanne 71.6 31.1 18 25 25.26 26.4
LaVallee 76.9 23.8 10 24 27.84 13.2
Lavaux 70.4 49.2 13 12 14.84 15.3
Morges 70.3 47.8 9 29 11.65 21.7
Moudon 68.5 57.9 19 31 75.19 25.0
Nyone 73.6 38.1 8 29 57.07 18.4
Payerne 78.1 27.1 10 18 34.65 12.5
Paysdenhaut 80.3 23.8 8 15 30.02 25.8
Rolle 81.9 50.6 9 14 90.33 20.8
Vevey 69.9 22.1 20 31 55.13 26.5
Yverdon 65.1 23.4 28 27 51.52 16.2
;
run;

/*
I'll start with basic tables & plots to explore the data,
looking at bi-variate distributions
*/
proc sgplot data=work.fertility;
	title1 "Scatter Plot: Agriculture vs. Fertility";
	SCATTER X=agriculture Y=fertility;
	REG     X=agriculture Y=fertility  /NOMARKERS;
	LOESS   X=agriculture Y=fertility  /NOMARKERS;
run;

proc sgplot data=work.fertility;
	title1 "Scatter Plot: Infant Mortality vs. Fertility";
	SCATTER X='infant.mortality'n Y=fertility;
	REG     X='infant.mortality'n Y=fertility  /NOMARKERS;
	LOESS   X='infant.mortality'n Y=fertility  /NOMARKERS;
run;

/*First attempt at multiple regression of all variables against fertility*/
proc reg data=work.fertility;
	title1 "Multiple Regression of Marital Fertility";
	model fertility=agriculture examination education catholic 'infant.mortality'n;
run;
quit;

/*Create an interaction term*/
data work.fertility2;
	set work.fertility;
	interact = catholic*education; * create interaction term;
	* bucket the continuous catholic share and education level into
	  low/mid/high groups so each is a usable CLASS variable in the
	  two-way GLM below -- this bundle's 28-row mock sample has too few
	  rows per exact value for a workable education*catholic design
	  otherwise (many empty cells / an unreliable near-perfect fit);
	if catholic < 30 then catholic_grp = 1;
	else catholic_grp = 2;
	if education < 12 then education_grp = 1;
	else education_grp = 2;
	keep fertility agriculture examination education catholic catholic_grp education_grp 'infant.mortality'n interact;
run;

proc reg data=work.fertility2;
	title1 "Multiple Regression of Marital Fertility with Interaction";
	model fertility=agriculture examination education catholic 'infant.mortality'n interact;
run;
quit;
/*p-value for the interaction is very low for the model*/

/*Compute simple efct of education on catholic*/
proc glm data=work.fertility2;
class education_grp catholic_grp;
model fertility=education_grp catholic_grp education_grp*catholic_grp;
lsmeans education_grp*catholic_grp / slice=catholic_grp;
run;
quit;
