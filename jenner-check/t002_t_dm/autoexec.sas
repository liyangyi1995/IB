/* jenner-check bundle setup for t_dm.sas */
options obs=100;  /* cap input rows for the captured run */

/* Upstream `rawr` (study data share, S:\...) and `tfldata` librefs are
   redirected to WORK; small mock raw datasets below supply the columns the
   demographics table program reads. */
libname rawr  (work);
libname tfldata (work);

data rawr.ds_elig;
  length subject $10 DSCAR_ELIG $40 DSCAR2_ELIG $120;
  subject="591-0114"; DSCAR_ELIG="CAR T Naive"; DSCAR2_ELIG="CAR T Naive after at least two or more prior lines of treatment"; output;
  subject="591-0306"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
  subject="591-0409"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
  subject="591-0116"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
run;

data rawr.ex;
  length subject $10;
  subject="591-0114"; EXDOSE=100; EXSTDT_INT=1893456000; output;
  subject="591-0306"; EXDOSE=100; EXSTDT_INT=1893542400; output;
  subject="591-0409"; EXDOSE=100; EXSTDT_INT=1893628800; output;
  subject="591-0116"; EXDOSE=100; EXSTDT_INT=1893715200; output;
run;

data rawr.dov;
  length subject $10 FolderName $20;
  subject="591-0114"; FolderName="Screening"; DOV_INT=1893456000; output;
  subject="591-0306"; FolderName="Screening"; DOV_INT=1893542400; output;
  subject="591-0409"; FolderName="Screening"; DOV_INT=1893628800; output;
  subject="591-0116"; FolderName="Screening"; DOV_INT=1893715200; output;
run;

data rawr.dm;
  length subject $10 sex $6 ethnic $30;
  RACEAMIND=0; RACEASIAN=0; RACEBLACK=0; RACEHAWPAC=0; RACEWHITE=0;
  subject="591-0114"; sex="Male";   ethnic="Not Hispanic or Latino"; RACEWHITE=1; BRTHDT_INT=-1577923200; output;
  subject="591-0306"; sex="Female"; ethnic="Hispanic or Latino";     RACEASIAN=1; BRTHDT_INT=-1262304000; output;
  subject="591-0409"; sex="Male";   ethnic="Not Hispanic or Latino"; RACEBLACK=1; BRTHDT_INT=-946771200;  output;
  subject="591-0116"; sex="Female"; ethnic="Not Stated";             RACEWHITE=1; BRTHDT_INT=-820454400;  output;
run;

data rawr.qs_ecog;
  length subject $10 FOLDER $6 QSSTAT_ECOG_STD $20;
  subject="591-0114"; FOLDER="SCR"; QSSTAT_ECOG_STD="0 - Fully active"; output;
  subject="591-0306"; FOLDER="SCR"; QSSTAT_ECOG_STD="1 - Restricted";  output;
  subject="591-0409"; FOLDER="SCR"; QSSTAT_ECOG_STD="2 - Ambulatory";  output;
  subject="591-0116"; FOLDER="SCR"; QSSTAT_ECOG_STD="1 - Restricted";  output;
run;

data rawr.echo;
  length subject $10 CVSTAT $3;
  subject="591-0114"; CVSTAT="Yes"; CVORRES_LVEF=60; output;
  subject="591-0306"; CVSTAT="Yes"; CVORRES_LVEF=58; output;
  subject="591-0409"; CVSTAT="Yes"; CVORRES_LVEF=62; output;
  subject="591-0116"; CVSTAT="Yes"; CVORRES_LVEF=55; output;
run;
