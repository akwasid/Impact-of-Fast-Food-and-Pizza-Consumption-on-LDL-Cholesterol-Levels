/* Adapted from "ILE sas.sas" (akwasid/Impact-of-Fast-Food-and-Pizza-Consumption-
   on-LDL-Cholesterol-Levels). Original reads NHANES 2015-2016 labs from a
   hardcoded local libname (ile.nhanes2016) and merges with the repo's own
   DBQ_I (Diet Behavior Questionnaire) extract by SEQN. This bundle inlines a
   small mock sample with the same NHANES column shapes so the Friedewald LDL
   derivation, filtering, sort/merge, and DBD900 recode run standalone -- the
   PROC steps and logic below are unmodified from the source script. */

data ilestart;
   input SEQN RIDAGEYR LBDHDD BMXBMI RIAGENDR RIDRETH1 DMDHREDU INDHHIN2
         LBXTC LBXSTR DIQ010 DIQ160;
   datalines;
83732 62 47 27.8 1 3 4 15 204 130 2 2
83733 53 28 30.8 1 3 3 6 158 220 2 2
83734 78 44 28.6 1 3 5 15 189 90 2 2
83735 56 40 42.4 2 4 4 9 165 150 1 1
83736 42 65 20.3 2 4 1 4 138 60 2 2
83737 72 38 34.7 1 5 5 14 210 175 2 3
83738 22 55 22.9 2 3 4 9 145 80 2 2
83739 32 50 25.1 2 1 3 15 178 110 2 2
83740 68 33 31.2 1 2 2 6 220 200 1 1
83741 45 60 19.8 2 5 5 15 150 70 2 2
83742 8 999 999 1 3 9 99 999 999 9 9
;
run;

*used Friedewald formula to calculate LDL;
data ilestart_filtered;
set ilestart;
LBDLDL = round(LBXTC-(LBDHDD+LBXSTR/5));
run;

data ilestart_raw;
set ilestart_filtered;
where LBDLDL is not missing;
run;

data ilestart_grp1;
set ilestart_filtered;
keep SEQN RIDAGEYR LBDHDD BMXBMI RIAGENDR RIDRETH1 DMDHREDU INDHHIN2 LBDLDL DIQ010 DIQ160;
run;

proc print data=ilestart_grp1;
run;

data DBQ_I;
   input SEQN DBD900;
   datalines;
83732 0
83733 3
83734 0
83735 7
83736 1
83737 0
83738 5
83739 2
83740 0
83741 1
83742 .
;
run;

data ilestart_grp2;
set DBQ_I;
keep SEQN DBD900;
run;

proc sort data=ilestart_grp1;
by SEQN;
run;

proc sort data=ilestart_grp2;
by SEQN;
run;

data merged_ILEdataset;
merge ilestart_grp1(in=a) ilestart_grp2(in=b);
by SEQN;
run;

proc print data=merged_ILEdataset;
run;

data merged_ILEfinal;
set merged_ILEdataset;
if DBD900=. then DBD900final=.;
else if DBD900=0 then DBD900final=0;
else if DBD900 =>1 then DBD900final=1;
run;

proc print data=merged_ILEfinal;
run;
