/*===============================================================================================================*
Program Name     : table_qc 
Program Path     : 
Program Language : SAS v9.4
_________________________________________________________________________________________________________________

Purpose          : QC314 ASH AESI(Table10)
_________________________________________________________________________________________________________________

Macro Parameters
None
_________________________________________________________________________________________________________________

Program Flow     : 
_________________________________________________________________________________________________________________

Mod   Date        Name               Description
---   ---------   --------------     ----------------------------------------------------------------------------
1.0   2024-07-15  Yangyi Li        Initial version
      
*================================================================================================================*/

/*
Structure dictates that setup.sas will load all the necessary 
subroutines for libraries, etc. Note that m_init.sas (a subroutine)   
loads raw, SDTM, and ADaM as read-only, so it is safe.
S:\stprog\spstools\sasmacros\ contains most macros loaded by local routines.
*/

*%include "S:\stprog\lyl797\studies\lyl797101\analysis\_develop\utilities\setup.sas";

*libname datachk "S:\stprog\lyl797\studies\lyl797101\analysis\scratch\stats\data_check";

libname rawr "S:\stprog\lyl314\studies\lyl314101\analysis\_develop\data\raw" access = read;
libname tfldata "S:\stats\IMPT314-101\Yangyi's QC\0725ASH\Result";

data naive;
	set rawr.ds_elig;
	if DSCAR_ELIG = "CAR T Naïve" or DSCAR2_ELIG = "Refractory disease or relapse within one year of first line therapy (second line)" or DSCAR2_ELIG = "CAR T Naïve after at least two or more prior lines of treatment";
	keep subject DSCAR_ELIG DSCAR2_ELIG;
	run;

proc sort;
	by subject;
	run;

data ex1;
	set naive;
	run;

data ex9;
	set ex1;
	length trt $50;
	if DSCAR2_ELIG = "Refractory disease or relapse within one year of first line therapy (second line)" then do;
		trt = "2L"; trtn = 1;
	end;
	if DSCAR_ELIG = "CAR T Naïve" or DSCAR2_ELIG = "CAR T Naïve after at least two or more prior lines of treatment" then do;
		trt = "3L"; trtn = 2;
	end;
	if trt > '';
	keep subject trt trtn;
	run;

data ex_add;
    length subject $10 trt $2 trtn 8;
    subject = "591-0114"; trt = "3L"; trtn = 2; output;
    subject = "591-0525"; trt = "3L"; trtn = 2; output;

    subject = "591-0306"; trt = "2L"; trtn = 1; output;
    subject = "591-0115"; trt = "2L"; trtn = 1; output;
    subject = "591-0116"; trt = "2L"; trtn = 1; output;
    subject = "591-0409"; trt = "2L"; trtn = 1; output;
    subject = "591-0410"; trt = "2L"; trtn = 1; output;
    subject = "591-0527"; trt = "2L"; trtn = 1; output;
    subject = "591-2006"; trt = "2L"; trtn = 1; output;
run;

data ex;
	set ex9 ex_add;
	run;

proc sort;
	by subject;
	run;

data ex3;
	set rawr.ex;
	ecstdt=input(compress(EXSTDT_RAW),date9.);
    ecstdtc=put(ecstdt,yymmdd10.);
	keep subject EXDOSE ecstdt ecstdtc;
	run;

proc sort;
	by subject;
	run;

data safety;
    merge ex(in=a) ex3(in=b);
    by subject;
    if a and b; 
    if trt ne '' and subject ne "591-0204" and subject ne "591-0207" and subject ne "591-1002";
run;

data trt; 
	set safety;
	by subject;
run;

data sat;
	set rawr.cm_therpst;
    satdt = input(compress(CMSTDT_RAW),date9.);
    satdtc = put(satdt,yymmdd10.);
    /*exstdtc=catx("T", put(exstdt,yymmdd10.),compress(ecsttim));
	exstdtm=input(exstdtc,E8601dt.);*/
	format satdt date9. /*exstdtm datetime15.*/;
	keep subject satdt satdtc /*exstdtm exstdtc*/;

proc sort;
	by subject satdt;
run;

data sat;
	set sat;
	by subject satdt;
	if first.subject;
run;

data trt; 
	merge safety(in=a) sat(in=b);
	by subject;
	if a;
run;

data teae;
	set rawr.ae;
	astdt = input(compress(AESTDT_RAW),date9.);
	astdtc = put(astdt,yymmdd10.);
	aendt = input(compress(AEENDT_RAW),date9.);
	aendtc = put(aendt,yymmdd10.);
	grade = input(scan(AESEV_STD, 2, " "), best.);
	format astdt aendt date9.;
	keep subject AETERM AETERM_PT AESTDT_RAW AEENDT_RAW astdt astdtc aendt aendtc grade AEOUT;
run; 

proc sort;
	by subject;
run;

data anal;
	merge trt(in=a) teae sat; 
	by subject;
	if a; *only get the safety analysis set;
run;

data anal1;
    set anal;
	if AETERM_PT = "Immune effector cell-associated neurotoxicity syndrome" or AETERM_PT = "Cytokine release syndrome";
    if satdt ne . then 
        min_date = min(ecstdt + 90, satdt);
    else 
        min_date = ecstdt + 90;
    if min_date >= astdt >= ecstdt;
run;

proc sort data = anal1;
	by subject astdt;
	run;

data crs;
	set anal1;
	if AETERM_PT = "Cytokine release syndrome";
	run;

proc sort data = crs out = crs1;
	by subject desending grade;
	run;

data crs1;
	set crs1;
	by subject descending grade;
	if first.subject;
	run;
	
data crs1;
	set crs1;
	output;
	grade = 9;
	output;
	run;

data icans;
	set anal1;
	if AETERM_PT = "Immune effector cell-associated neurotoxicity syndrome";
	run;

proc sort data = icans out = icans1;
	by subject desending grade;
	run;

data icans1;
	set icans1;
	by subject descending grade;
	if first.subject;
	run;

data icans1;
	set icans1;
	output;
	grade = 9;
	output;
	run;

data anal2;
	set crs1 icans1;
	output;
	trt = "Total";
	trtn = 9;
	output;
	run;

proc sql noprint;
create table tot as
select distinct trt, trtn, count(distinct subject) as count
from anal where trtn >. group by trt order by trt;
quit;

data _null_;
     set tot;
         call symput('tot'||strip(put(trtn,best.)),strip(put(count,best.)));
run ;
%put &tot1 &tot2 &tot9;

proc sql noprint;
create table aesi as
select distinct trt, trtn, AETERM_PT, grade, count(distinct subject) as num, 1 as ord
from anal2 where trtn >. group by trt, AETERM_PT, grade order by trt, AETERM_PT, grade;
quit;






