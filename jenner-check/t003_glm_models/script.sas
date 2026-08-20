/* Adapted from "ILE sas.sas" (akwasid/Impact-of-Fast-Food-and-Pizza-Consumption-
   on-LDL-Cholesterol-Levels). Exercises the repo's unadjusted and Model 1
   PROC GLM regressions of LDL cholesterol (LBDLDL) on fast-food/pizza
   consumption (DBD900final) exactly as written -- CLASS/MODEL/LSMEANS
   statements are unmodified from the source script -- against a small inline
   mock sample built from the same merged analysis dataset shape. */

data ILEfinal;
   input SEQN RIDAGEYR LBDHDD BMXBMI RIAGENDR RIDRETH1 DMDHREDU INDHHIN2
         LBDLDL DBD900final;
   datalines;
83732 62 47 27.8 1 3 4 15 127 0
83733 53 28 30.8 1 3 3 6 174 1
83734 78 44 28.6 1 3 5 15 127 0
83735 56 40 42.4 2 4 4 9 95 1
83736 42 65 20.3 2 4 1 4 61 1
83737 72 38 34.7 1 5 5 14 137 0
83738 22 55 22.9 2 3 4 9 74 1
83739 32 50 25.1 2 1 3 15 106 1
83740 68 33 31.2 1 2 2 6 147 0
83741 45 60 19.8 2 5 5 15 76 1
83743 39 52 24.5 1 4 4 6 118 0
83744 61 30 29.1 2 3 5 9 165 1
83745 25 48 21.7 1 5 3 15 88 1
83746 58 42 26.9 2 3 4 6 131 0
83747 33 36 33.4 1 1 2 4 156 1
;
run;

proc format;
value RIAGENDRf 1="Male" 2="Female" . =' ';
value RIDRETH1f 1='Mexican American' 2='Other Hispanic' 3='Non-Hispanic White' 4='Non-Hispanic Black' 5='Other Race - Including Multi-Racial' . =' ';
value DBD900finalf 0='No' 1='Yes'. =' ';
run;

data ILEfinal;
set ILEfinal;
format RIAGENDR RIAGENDRf. RIDRETH1 RIDRETH1f. DBD900final DBD900finalf.;
run;

*Model testing=unadjusted;
proc glm data=ILEfinal;
class DBD900final(ref='No');
model LBDLDL=DBD900final/solution clparm;
lsmeans DBD900final /tdiff adjust=tukey cl;
run;

*Model 1;
proc glm data=ILEfinal;
class DBD900final(ref='No')RIAGENDR(ref='Female') RIDRETH1(ref='Non-Hispanic White');
model LBDLDL=DBD900final RIDAGEYR LBDHDD BMXBMI RIAGENDR RIDRETH1 /solution clparm;
run;
