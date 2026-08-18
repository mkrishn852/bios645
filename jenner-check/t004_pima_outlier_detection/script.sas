/* jenner-check bundle: adapted from HW5_MKrishnamoorthy.sas
 * Original reads a Pima-style fasting-glucose extract via LIBNAME/INFILE
 * from a hardcoded student home path. The core analysis pipeline below
 * (exploratory scatterplots, MEANS, the multiple regression, the residual
 * extraction + QQPLOT, the outlier flagging by row id, dataset stacking,
 * and a highlighted-outlier scatterplot) is copied unmodified in structure;
 * the data source is a small inline sample with the same six-column
 * layout, the four flagged row ids are rescaled to this bundle's row count
 * (24 rows instead of the original's several hundred), and the original's
 * five exploratory scatterplots / two highlight plots / RESIDUALS(SMOOTH)
 * ODS panels are trimmed to two and one respectively so the bundle fits
 * the hosted API's anonymous-tier execution budget.
 */

data work.pima;
	input glucose pregnancies dia_bp skin_fold bmi age;
	datalines;
148 6 72 35 33.6 50
85 1 66 29 26.6 31
183 8 64 0 23.3 32
89 1 66 23 28.1 21
137 0 40 35 43.1 33
116 5 74 0 25.6 30
78 3 50 32 31.0 26
115 1 70 30 34.6 25
197 2 70 45 30.5 53
189 5 110 0 30.5 63
166 8 74 0 25.8 51
100 4 68 28 30.8 27
118 4 70 41 39.0 22
107 2 74 0 29.6 25
103 8 60 0 34.0 31
115 3 76 0 30.9 32
126 0 74 0 29.0 27
99 1 68 35 30.0 21
196 5 90 40 39.8 41
119 2 88 30 34.9 27
143 5 78 0 30.5 44
125 6 76 0 33.1 30
147 8 68 0 32.9 33
97 1 66 15 23.2 21
;
run;

/*
I'll start with basic tables & plots to explore the data,
looking at bi-variate distributions
*/
proc sgplot data=work.pima;
	title1 "Scatter Plot: Pregnancies vs. plasma glucose concentration";
	SCATTER X=pregnancies Y=glucose;
	REG     X=pregnancies Y=glucose  /NOMARKERS;
	LOESS   X=pregnancies Y=glucose  /NOMARKERS;
run;

proc sgplot data=work.pima;
	title1 "Scatter Plot: age vs. plasma glucose concentration";
	SCATTER X=age Y=glucose;
	REG     X=age Y=glucose  /NOMARKERS;
	LOESS   X=age Y=glucose  /NOMARKERS;
run;

/* Looking at the distribution of each variable independently
*/
proc means data=work.pima N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	title1 "Distribution of Variables in Pima Dataset";
	var glucose pregnancies dia_bp skin_fold bmi age;
run;

/*First attempt at multiple regression of all variables against glucose concentration*/
proc reg data=work.pima;
	title1 "Multiple Regression of Glucose Concentration Levels";
	model glucose=pregnancies dia_bp skin_fold bmi age;
run;

/*outliers in the residuals plot, so let's take a closer look at residuals*/
PROC REG DATA=work.pima NOPRINT;
	MODEL  glucose=pregnancies dia_bp skin_fold bmi age;
	OUTPUT OUT=pima_resids RESIDUAL=resids;
RUN;
QUIT;

PROC UNIVARIATE DATA=pima_resids;
	VAR    resids;
	QQPLOT resids;  * added a larger qq-plot for good measure;
RUN;

/*keep track of residuals outliers in dataset pima_resids2*/
DATA pima_resids2;
	SET pima_resids;
	id = _N_;    * this adds a row number I can use;
	IF id = 3 OR id = 9 OR id=17 OR id=24 THEN
		OUTPUT;  * i.e., I'm dropping all other rows;
RUN;
PROC PRINT DATA=pima_resids2;
RUN;

/*Create a dataset to plot these points distinctly*/
DATA pima_resids3;
	SET pima_resids2;
	outliers = glucose;   * I'm calling height 'outliers' so;
	npregnancies = pregnancies;     *  my eventual plot will be labeled;
	DROP glucose pregnancies dia_bp skin_fold bmi age resids id;
RUN;

DATA pima_resids4;
	* stacking these datasets;
	SET pima_resids    pima_resids3;
RUN;

* we can now plot the data and highlight the potential outliers;
PROC SGPLOT DATA=pima_resids4;
	SCATTER X=pregnancies     Y=glucose;
	REG     X=pregnancies     Y=glucose   /NOMARKERS;
	SCATTER X=npregnancies Y=outliers /MARKERATTRS=(SYMBOL=CircleFilled
                                                SIZE=10);
RUN;

/*
As a sensitivity analysis, we can refit the model with these
four deleted.
*/
PROC REG DATA=pima_resids;
	MODEL glucose=pregnancies dia_bp skin_fold bmi age /clb;
	WHERE resids BETWEEN -70 AND 77;
RUN;
QUIT;
