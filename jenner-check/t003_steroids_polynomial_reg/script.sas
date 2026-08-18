/* jenner-check bundle: adapted from HW4_Krishnamoorthy.sas
 * Original reads an age/steroid-level extract via LIBNAME/INFILE from a
 * hardcoded student home path. Every PROC step below (including the
 * squared-term DATA step and the three polynomial re-fits) is copied
 * unmodified; only the data source is swapped for a small inline sample
 * with the same two-column layout (age, steroid level).
 */

data work.steroids;
	input age steroid;
	datalines;
8 24.5
10 25.1
10 24.9
12 26.4
14 27.0
16 27.5
16 27.9
18 28.6
20 29.2
20 27.0
22 28.6
24 24.9
24 23.5
26 24.1
26 22.8
28 23.4
28 20.9
30 22.0
32 20.5
32 21.6
34 19.8
36 20.2
36 18.9
38 18.3
38 17.5
40 17.9
40 16.2
42 16.8
42 15.4
44 15.9
;
run;

/*
I'll start with basic tables & plots to explore the data,
looking at bi-variate distributions
*/
proc sgplot data=work.steroids;
	title1 "Scatter Plot: Women's Age vs. Level of Steroid in Bloodstream";
	scatter X=age Y=steroid;
	reg     X=age Y=steroid  /nomarkers;
run;

/* Looking at the distribution of each variable independently
*/
proc means data=work.steroids N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	title1 "Distribution of Variables Age and Steroid Level";
	var age steroid;
run;

/* Regression Attempt #1 on dataset is straightforward
*/
proc reg data=work.steroids plots=(residuals(smooth));
title1 "Regressing Steroid Level in Bloodstream on Age";
model steroid=age /clb;
run;
quit;

data work.steroids2;       * the new dataset is made by;
	set work.steroids;     * reading in the original;
	age2 = age**2; * then adding 2 new vars by;
	steroid2 = steroid**2;    * squaring the original ones;
run;

*Running regressions on different polynomial possibilities;
proc reg data=work.steroids2 plots=(residuals(smooth));
title1 "Regressing Steroid Level in Bloodstream squared on Age squared";
model steroid2=age2 /clb;
run;

proc reg data=work.steroids2 plots=(residuals(smooth));
title1 "Regressing Steroid Level in Bloodstream squared on Age";
model steroid2=age /clb;
run;

proc reg data=work.steroids2 plots=(residuals(smooth));
title1 "Regressing Steroid Level in Bloodstream on Age squared";
model steroid=age2 /clb;
run;
quit;
