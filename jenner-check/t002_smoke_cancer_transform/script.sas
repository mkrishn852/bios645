/* jenner-check bundle: adapted from HW3_Krishnamoorthy.sas
 * Original reads a state-level smoking/cancer-mortality extract via
 * LIBNAME/INFILE from a hardcoded student home path. Every PROC step below
 * (including the log() and reciprocal transforms and the re-fit regressions)
 * is copied unmodified; only the data source is swapped for a small inline
 * sample with the same 6-column layout (state, per-capita cigarette sales,
 * bladder/lung/kidney cancer deaths per 100k, leukemia deaths per 100k).
 */

data work.smokecancer;
	input state :$2. cig blad lung kid leuk;
	label state="State" cig="Number of packs of cigarettes sold per capita"
	blad="Number of deaths from bladder cancer per 100k in the population"
	lung="Number of deaths from lung cancer per 100k in the population"
	kid="Number of deaths from kidney cancer per 100k in the population"
	leuk="Number of deaths from leukemia per 100k in the population";
	datalines;
AL 18.20 2.90 17.05 1.59 6.15
AK 25.82 3.52 19.80 2.75 6.61
AZ 18.24 2.99 15.98 2.02 6.71
AR 16.11 2.66 15.08 1.39 5.75
CA 26.63 4.19 22.90 2.86 6.28
CO 21.68 3.34 18.70 2.31 6.62
CT 27.42 3.90 20.71 2.75 7.29
DE 27.32 4.06 20.79 2.61 6.90
FL 22.94 3.11 22.05 2.31 5.92
GA 18.89 3.10 15.51 1.60 5.85
HI 21.16 3.44 15.72 2.19 6.13
ID 16.79 2.66 13.19 1.66 6.05
IL 24.47 3.98 20.94 2.55 7.10
IN 22.15 3.42 18.61 2.28 6.31
IA 19.53 3.05 16.83 1.98 6.42
KS 19.42 2.87 16.35 1.98 6.36
KY 22.72 2.62 20.09 1.66 5.84
LA 22.55 3.03 21.36 1.87 5.29
ME 27.34 3.98 20.55 2.51 6.99
MD 26.75 3.75 20.72 2.65 6.75
;
run;

/*
I'll start with basic tables & plots to explore the data,
looking at bi-variate distributions
*/
proc sgplot data=work.smokecancer;
	title1 "Scatter Plot: Cigarette Sales vs Bladder Cancer Deaths per 100K";
	scatter X=cig Y=blad;
	reg     X=cig Y=blad  /nomarkers;
run;
proc sgplot data=work.smokecancer;
	title1 "Scatter Plot: Cigarette Sales vs Lung Cancer Deaths per 100K";
	scatter X=cig Y=lung;
	reg     X=cig Y=lung  /nomarkers;
run;
proc sgplot data=work.smokecancer;
	title1 "Scatter Plot: Cigarette Sales vs Kidney Cancer Deaths per 100K";
	scatter X=cig Y=kid;
	reg     X=cig Y=kid  /nomarkers;
run;
proc sgplot data=work.smokecancer;
	title1 "Scatter Plot: Cigarette Sales vs Leukemia Deaths per 100K";
	scatter X=cig Y=leuk;
	reg     X=cig Y=leuk  /nomarkers;
run;

/* Looking at the distribution of each variable independently
*/
proc means data=work.smokecancer N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	var cig blad lung kid leuk;
run;

/* Regression Attempt #1 on dataset is straightforward
*/
proc reg data=work.smokecancer;
title1 "Regressing Lung Cancer Death Rate on Cigarette Sales";
model lung=cig /clb;
run;
quit;

* this code will create a new dataset that is transformed;
DATA work.smokecancer2;
	SET work.smokecancer;
	y_ln  = log(lung);    * I'll try the log & the reciprocal;
	y_rcp = 1/lung;
RUN;

* here I re-fit these models with the transformed versions;
/* Regression Attempt #2 on dataset regresses ln(lung cancer deaths) on cigarettes
Regression Attempt #2 on dataset regresses 1/(lung cancer deaths) on cigarettes
*/
PROC REG DATA=work.smokecancer2;
	title1 "Regressing Ln(Lung Cancer Death Rate) on Cigarette Sales";
	MODEL y_ln=cig /clb;
PROC REG DATA=work.smokecancer2;
	title1 "Regressing 1/(Lung Cancer Death Rate) on Cigarette Sales";
	MODEL y_rcp=cig /clb;
RUN;
QUIT;
