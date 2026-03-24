/*===============================================================================================================*
Program Name     : table_qc 
Program Path     : 
Program Language : SAS v9.4
_________________________________________________________________________________________________________________

Purpose          : QC314 ASH AESI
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

data trttot; 
	set anal;
	output;
	trt="Total";
	trtn=9;
	output;
run;

data anal1;
    set anal;
	if AETERM_PT = "Immune effector cell-associated neurotoxicity syndrome" or AETERM_PT = "Cytokine Release Syndrome";
    if satdt ne . then 
        min_date = min(ecstdt + 90, satdt);
    else 
        min_date = ecstdt + 90;
    if min_date >= astdt >= ecstdt;
run;

proc sort data = anal1;
	by subject astdt;
	run;

data icans;
	set anal1;
	by subject astdt;
	if first.subject;
	icans_stdt = astdt;
	icans_endt = aendt;
	keep subject trt trtn ecstdt AEOUT icans_stdt icans_endt;
	run;

proc sort;
	by subject;
	run;

data g3_icans;
	set anal1;
	if grade >= 3;
	run;

proc sort data = g3_icans;
	by subject astdt;
	run;

data g3icans;
	set g3_icans;
	by subject astdt;
	if first.subject;
	g3icans_stdt = astdt;
	g3icans_endt = aendt;
	keep subject g3icans_stdt g3icans_endt astdtc aendt;
	run;
	
data anal2;
	merge icans g3icans;
	by subject;
	crs_dt = icans_stdt - ecstdt + 1;
	g3crs_dt = g3icans_stdt - ecstdt + 1;
	crs_resdt = icans_endt - icans_stdt + 1;
 	g3crs_resdt = g3icans_endt - g3icans_stdt + 1;
	run;

data anal3;
	set anal2;
	output;
	trt="Total";
	trtn=9;
	output;
run;

proc sql noprint;
create table tot as
select distinct trt, trtn, count(distinct subject) as count
from trttot where trtn >. group by trt order by trt;
quit;

data _null_;
     set tot;
         call symput('tot'||strip(put(trtn,best.)),strip(put(count,best.)));
run ;
%put &tot2 &tot3 &tot4 &tot5 &tot1 &tot9;

%macro md1(var=,dec1=,dec2=,dec3=);
proc sort data=anal3; by trtn;run;
proc means data=anal3 noprint;
     var &var;
       by trtn;
     output out=&var n=n1 mean=mean1 std=std1 stderr=se1 median=median1 min=min1 max=max1 Q1=Q1 Q3=Q3;
run;

data &var ;
     set &var;
       by trtn;
     length nc meansdc medianc  minmaxc Q1Q3c $20;
     nc        = compress(put(n1 ,3.));
       meansdc   = compress(put(mean1 ,7.&dec2))||' ('||compress(put(std1 ,7.&dec2))||')';
       medianc   = compress(put(median1 ,7.&dec2));
       minmaxc   = compress(put(min1 ,7.&dec1))||', '||compress(put(max1 ,7.&dec1));
	   Q1Q3c   = compress(put(Q1 ,7.&dec2))||', '||compress(put(Q3 ,7.&dec2));
proc sort;
     by trtn;
run;

proc transpose data=&var out=t&var prefix=col;
     var nc meansdc  medianc Q1Q3c minmaxc ;
     id trtn;
run;
data t&var. ;
     set t&var;
     if _name_ = "nc"    then subseq = 1;
     if _name_ = "meansdc" then subseq = 2;
     if _name_ = "medianc"  then subseq = 3;
	 if _name_ = "Q1Q3c" then subseq = 4;
     if _name_ = "minmaxc"  then subseq = 5;

     length col_1 $80;
     if subseq = 1 then col_1 = 'N' ;
	 else if subseq = 2 then col_1 = 'Mean (SD)' ;
     else if subseq = 3 then col_1 = 'Median' ;
	 else if subseq = 4 then col_1 = 'Q1, Q3' ;
     else if subseq = 5 then col_1 = 'Min, Max' ;
*proc print;
run;

%mend md1;
%md1 (var=crs_dt,dec1=0,dec2=1);
%md1 (var=g3crs_dt,dec1=0,dec2=1);
%md1 (var=crs_resdt,dec1=0,dec2=1);
%md1 (var=g3crs_resdt,dec1=0,dec2=1);











