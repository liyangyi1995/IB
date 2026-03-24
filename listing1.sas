/*===============================================================================================================*
Program Name     : table_qc 
Program Path     : 
Program Language : SAS v9.4
_________________________________________________________________________________________________________________

Purpose          : QC314 ASH Listing 1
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

proc sort;
	by subject;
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
	keep subject EXDOSE EXSTDT_INT;
	run;

proc sort;
	by subject;
	run;

data safety;
    merge ex(in=a) ex3(in=b);
    by subject;
    if a; 
    if trt ne '';
run;

data demo1;
	set rawr.dm;
	run;

proc sort;
	by subject;
	run;

data dov;
	set rawr.dov;
	if FolderName = "Screening";
	keep subject DOV_INT;
	run;

proc sort;
	by subject;
	run;

data demo;
	merge demo1 dov;
	by subject;
	BRTHDT_DATE = datepart(BRTHDT_INT);
    DOV_DATE = datepart(DOV_INT);
	age = floor(yrdif(BRTHDT_DATE, DOV_DATE, 'ACTUAL'));
	run;

data dm;
     set demo;
keep subject age sex;
run;

proc sort;
	by subject;
	run;

data bridge;
	set rawr.bridge;
    BRIDGSDT=input(compress(BRIDGESTDT_RAW),date9.);
	BRIDGEDT=input(compress(BRIDGEENDT_RAW),date9.);
	keep subject BRIDGSDT BRIDGESTDT_RAW BRIDGEDT BRIDGEENDT_RAW;
	format BRIDGSDT BRIDGEDT date9.;
	run;

proc sort;
	by subject BRIDGSDT;
	run;

data ft_bridge;
	set bridge;
	by subject BRIDGSDT;
	if  first.subject;
	bridge_start=BRIDGSDT;
    keep subject bridge_start;
	run;

proc sort data=bridge;
	by subject BRIDGEDT;
	run;

data ed_bridge;
	set bridge;
	by subject BRIDGEDT;
	if  last.subject;
	bridge_end=BRIDGEDT;
    keep subject bridge_end;
	run;

data bridge_c;
	merge ft_bridge ed_bridge;
	by subject;
	format bridge_start bridge_end date9.;
	run;

data disease;
	set rawr.mh_ca;
	if MHTERM_CA = "Diffuse Large B-cell Lymphoma (DLBCL)" then disease = "DLBCL";
	else if MHTERM_CA = "High-Grade B-cell Lymphoma (HGBL) with or without MYC and BCL2 and/or BCL6 rearrangement" then disease = "HGBL";
	else if MHTERM_CA = "DLBCL arising from follicular lymphoma (transformed follicular lymphoma (TFL))" then disease = "TFL"; 
	else if MHTERM_CA = "Primary Mediastinal (thymic) large B-cell Lymphoma (PMBCL)" then disease = "PMBCL";
	else if MHTERM_CA = "Other" then disease = "Other";
	keep subject disease;
	run;

proc sort;
	by subject;
	run;

data ldc;
	set rawr.ex_chemo;
	if EXSTDT_CHEMO2_RAW > '';
	keep subject EXSTDT_CHEMO2_RAW EXSTDT_CHEMO2_INT;
	run;

proc sort data = ldc;
	by subject EXSTDT_CHEMO2_INT;
	run;

data ldc_start;
	set ldc;
	by subject EXSTDT_CHEMO2_INT;
	if first.subject;
	ldc_start = compress(EXSTDT_CHEMO2_RAW);
	keep subject ldc_start;
	run;

data ldc_end;
	set ldc;
	by subject EXSTDT_CHEMO2_INT;
	if last.subject;
	ldc_end = compress(EXSTDT_CHEMO2_RAW);
	keep subject ldc_end;
	run;

data ldc_c;
	merge ldc_start ldc_end;
	by subject;
	run;

proc sort;
	by subject;
	run;

data eot;
	set rawr.ds_eot;
	keep subject DSDECOD_EOT;

proc sort;
	by subject;
	run;

data death;
	set rawr.dd;
	keep subject DDDTCOL;
	run;

proc sort;
	by subject;
	run;

data leuka;
	set rawr.leuka;
	if LEUKASTAT = "Yes";
	keep subject LEUKADT_RAW;
	run;

proc sort;
	by subject;
	run;

data all;
	merge safety(in=a) dm bridge_c disease ldc_c eot death leuka(in=b); 
	by subject;
	if a and b; *only get the safety analysis set;
run;

data tfldata.listing1;
	set all;
run;




