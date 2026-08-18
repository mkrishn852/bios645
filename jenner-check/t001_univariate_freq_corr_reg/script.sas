/* jenner-check bundle: adapted from HW1_Krishnamoorthy.sas
 * Original reads an external tab-delimited survey extract via LIBNAME/INFILE
 * from a hardcoded student home path. Here the same INPUT/LABEL statement
 * and every PROC step below are copied unmodified; only the data source is
 * swapped for a small inline synthetic sample with the same column layout
 * (region, age, education, income, health, height, happiness, partner
 * height/education/income) so the script runs standalone.
 */

DATA work.Chinese_age;
	INPUT R_region :$13. R_age    R_edu :$10. R_income R_health :$9. R_height
	      R_happy  :$15. A_height A_edu :$10. A_income;
    LABEL R_region = "Respondent's region"
    R_age = "Respondent's age"
    R_edu = "Respondent's education level"
    R_income = "Respondent's monthly income"
    R_health = "Self-reported health status"
    R_height = "Respondent's height"
    R_happy = "Self-reported happiness"
    A_height = "Height of woman's partner"
    A_edu = "Education level of woman's partner"
    A_income = "Monthly income of woman's partner";
	DATALINES;
Beijing 34 College 4200 Good 162 Happy 175 College 5100
Shanghai 29 HighSchool 3100 Good 158 VeryHappy 172 College 4800
Guangdong 41 College 5200 Fair 165 Neutral 178 HighSchool 3900
Sichuan 37 MiddleSchool 2200 Poor 155 Unhappy 168 MiddleSchool 2100
Hebei 45 HighSchool 2800 Good 160 Happy 173 HighSchool 3000
Henan 52 MiddleSchool 1900 Fair 157 Neutral 170 MiddleSchool 2050
Zhejiang 31 College 4700 VeryGood 163 VeryHappy 177 College 5300
Jiangsu 39 College 4300 Good 161 Happy 176 College 4600
Fujian 27 HighSchool 2600 Good 159 Happy 174 HighSchool 2900
Hunan 48 MiddleSchool 2000 Fair 156 Neutral 169 MiddleSchool 2000
Beijing 33 College 4600 VeryGood 164 VeryHappy 179 College 5200
Shanghai 44 College 4900 Good 162 Happy 175 College 4700
Guangdong 36 HighSchool 3000 Fair 158 Neutral 171 HighSchool 3200
Sichuan 40 MiddleSchool 2100 Poor 154 Unhappy 167 MiddleSchool 1950
Hebei 30 HighSchool 2700 Good 160 Happy 172 HighSchool 3100
Henan 55 MiddleSchool 1800 Poor 155 Unhappy 168 MiddleSchool 1900
Zhejiang 28 College 4500 VeryGood 163 VeryHappy 178 College 5000
Jiangsu 42 College 4100 Good 161 Happy 174 College 4400
Fujian 35 HighSchool 2900 Good 159 Happy 173 HighSchool 3050
Hunan 47 MiddleSchool 2050 Fair 157 Neutral 169 MiddleSchool 2100
;
RUN;

*Compute the univariate descriptives for continuous variables;
*Create histograms to provide a summary of the distribution of the continuous variables;
title1 "Proc Univariate: Continuous Variable Distributions";
PROC UNIVARIATE DATA=work.Chinese_age;
	histogram R_age R_income R_height A_height A_income/normal(noprint);
RUN;

*Compute the frequency distribution for categorical variables;
*Create frequency plots to provide a visual summary of the distributions of the categorical variables;
title1 "Proc Freq: Categorical Variable Distributions";
PROC FREQ DATA=work.Chinese_age;
	TABLES R_region R_edu R_health R_happy A_edu /NOCUM PLOTS=freqplot;
RUN;

*Continuous-Continuous Pair;
*Show Correlation Tables between Age and Height of Respondent;
*Create regression model and calculate the confidence interval of the slope;
*Save variables in the estimated model as intercept and slope;
*Create scatterplot with regression line to represent the relationship between age and height;
*Include slope and intercept;
title1 "Continuous-Continuous Pair Relationship Model";
PROC CORR DATA=work.Chinese_age NOSIMPLE;
	title2 'Bivariate Correlation for Continuous Variable Pair using PROC CORR';
	var R_age R_height;
RUN;

PROC REG DATA=work.Chinese_age PLOTS=NONE;
	title2 "Regression Model for Continuous Variable Pair using PROC REG";
	MODEL R_height=R_age/CLB;
RUN;
QUIT;

PROC SGPLOT DATA=work.Chinese_age;
	title2 "Scatter Plot: Relationship between Continuous Variables R_age and R_height";
	SCATTER X=R_age Y=R_height / TRANSPARENCY=0.7;
	REG     X=R_age Y=R_height;  * this draws a regression line over the scatterplot;
RUN;

*Continuous-Categorical Pair;
*Use PROC MEANS to show the relationship of mean age as a function of self-reported health;
*Create a boxplot to show visual relationship;
title1 "Continuous-Categorical Pair Relationship Model";
PROC MEANS DATA=work.Chinese_age N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3 NONOBS;
	title2 'Bivariate Relationship for Continuous-Categorical Variable Pair using PROC MEANS';
	VAR   R_age;
	CLASS R_health;
RUN;

PROC SGPLOT DATA=work.Chinese_age;
	title2 "Box Plot: Health Self-Reported Responses vs. Age";
	hbox R_age / category = R_health;
RUN;

*Categorical-Categorical Pair;
*Use PROC FREQ to create a table and a frequency plot of health vs. education level;
title1 "Categorical-Categorical Pair Relationship Model";
PROC FREQ DATA=work.Chinese_age;
	title2 "Bivariate Relationship for Categorical-Categorical Variable Pair using PROC FREQ";
	TABLES R_health*R_edu / plots=freqplot NOCOL NOPCT;
	label R_health = "Health";
RUN;
