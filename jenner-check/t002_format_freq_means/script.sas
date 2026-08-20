/* Adapted from "ILE sas.sas" (akwasid/Impact-of-Fast-Food-and-Pizza-Consumption-
   on-LDL-Cholesterol-Levels). This bundle exercises the repo's PROC FORMAT
   value lists and the PROC FREQ / PROC MEANS summary stage exactly as
   written, against a small inline mock sample built from the same merged
   analysis dataset shape the original script produces (merged_ILEfinal). */

data merged_ILEfinal;
   input SEQN RIDAGEYR LBDHDD BMXBMI RIAGENDR RIDRETH1 DMDHREDU INDHHIN2
         LBDLDL DIQ010 DIQ160 DBD900final;
   datalines;
83732 62 47 27.8 1 3 4 15 127 2 2 0
83733 53 28 30.8 1 3 3 6 174 2 2 1
83734 78 44 28.6 1 3 5 15 127 2 2 0
83735 56 40 42.4 2 4 4 9 95 1 1 1
83736 42 65 20.3 2 4 1 4 61 2 2 1
83737 72 38 34.7 1 5 5 14 137 2 3 0
83738 22 55 22.9 2 3 4 9 74 2 2 1
83739 32 50 25.1 2 1 3 15 106 2 2 1
83740 68 33 31.2 1 2 2 6 147 1 1 0
83741 45 60 19.8 2 5 5 15 76 2 2 1
;
run;

proc format;
value RIAGENDRf 1="Male" 2="Female" . =' ';
value RIDRETH1f 1='Mexican American' 2='Other Hispanic' 3='Non-Hispanic White' 4='Non-Hispanic Black' 5='Other Race - Including Multi-Racial' . =' ';
value DMDHREDUf 1='Less Than 9th Grade' 2='9-11th Grade' 3='High School Grad/GED or Equivalent' 4='Some College or AA degree' 5='College Graduate or above' 9='Do not know' . =' ';
value INDHHIN2f 1,2,3,4,5,12,13='$ 0 to $ 24,999'  6,7,8='$25,000 to $54,999' 9,10,14='$55,000 to $99,999' 15='$100,000 and Over' 77='Refused' 99='Do not know'. =' ';
value DBD900finalf 0='No' 1='Yes'. =' ';
value DIQ010f 1='Yes' 2='No' 3='Borderline' 7='Refused' 9='Do not know'. =' ';
value DIQ160f 1='Yes' 2='No' 3='Borderline' 7='Refused' 9='Do not know' . =' ';
run;

data ILEfinal22;
set merged_ILEfinal;
format RIAGENDR RIAGENDRf. RIDRETH1 RIDRETH1f. DMDHREDU DMDHREDUf. INDHHIN2 INDHHIN2f. DBD900final DBD900finalf. DIQ010 DIQ010f. DIQ160 DIQ160f. ;
run;

data ILEfinal;
set ILEfinal22;
where LBDLDL is not missing;
run;

proc sort data=ILEfinal;
by DBD900final;
run;

proc print data=ILEfinal;
run;

proc freq data=ILEfinal;
tables RIDAGEYR;
run;

proc freq data=ILEfinal;
tables DBD900final;
run;

proc means data=ILEfinal mean std maxdec=2;
var RIDAGEYR BMXBMI LBDLDL LBDHDD;
by DBD900final;
run;

proc freq data=ILEfinal;
tables RIAGENDR RIDRETH1 DMDHREDU INDHHIN2 DIQ010 DIQ160;
by DBD900final;
run;
