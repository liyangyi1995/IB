/* jenner-check bundle setup for listing1.sas */
options obs=100;  /* cap input rows for the captured run */

/* The upstream program reads its inputs from a `rawr` libref pointing at a
   study data share (S:\...) and writes to a `tfldata` libref. Both are
   redirected to WORK here, and small mock raw datasets matching the columns
   the program reads are built below so the program's own logic runs. */
libname rawr  (work);
libname tfldata (work);

/* --- mock raw datasets (columns as read by listing1.sas) --- */
data rawr.ds_elig;
  length subject $10 DSCAR_ELIG $40 DSCAR2_ELIG $120;
  subject="591-0114"; DSCAR_ELIG="CAR T Naive"; DSCAR2_ELIG="CAR T Naive after at least two or more prior lines of treatment"; output;
  subject="591-0306"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
  subject="591-0409"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
run;

data rawr.ex;
  length subject $10;
  subject="591-0114"; EXDOSE=100; EXSTDT_INT=1893456000; output; /* datetime */
  subject="591-0306"; EXDOSE=100; EXSTDT_INT=1893542400; output;
  subject="591-0409"; EXDOSE=100; EXSTDT_INT=1893628800; output;
run;

data rawr.dm;
  length subject $10 sex $6;
  subject="591-0114"; sex="Male";   BRTHDT_INT=-1577923200; output; /* datetime of birth */
  subject="591-0306"; sex="Female"; BRTHDT_INT=-1262304000; output;
  subject="591-0409"; sex="Male";   BRTHDT_INT=-946771200;  output;
run;

data rawr.dov;
  length subject $10 FolderName $20;
  subject="591-0114"; FolderName="Screening"; DOV_INT=1893456000; output;
  subject="591-0306"; FolderName="Screening"; DOV_INT=1893542400; output;
  subject="591-0409"; FolderName="Screening"; DOV_INT=1893628800; output;
run;

data rawr.bridge;
  length subject $10 BRIDGESTDT_RAW $9 BRIDGEENDT_RAW $9;
  subject="591-0114"; BRIDGESTDT_RAW="01JAN2025"; BRIDGEENDT_RAW="05JAN2025"; output;
  subject="591-0306"; BRIDGESTDT_RAW="02JAN2025"; BRIDGEENDT_RAW="06JAN2025"; output;
run;

data rawr.mh_ca;
  length subject $10 MHTERM_CA $120;
  subject="591-0114"; MHTERM_CA="Diffuse Large B-cell Lymphoma (DLBCL)"; output;
  subject="591-0306"; MHTERM_CA="Primary Mediastinal (thymic) large B-cell Lymphoma (PMBCL)"; output;
  subject="591-0409"; MHTERM_CA="Other"; output;
run;

data rawr.ex_chemo;
  length subject $10 EXSTDT_CHEMO2_RAW $9;
  subject="591-0114"; EXSTDT_CHEMO2_RAW="01JAN2025"; EXSTDT_CHEMO2_INT=1893456000; output;
  subject="591-0114"; EXSTDT_CHEMO2_RAW="03JAN2025"; EXSTDT_CHEMO2_INT=1893628800; output;
  subject="591-0306"; EXSTDT_CHEMO2_RAW="02JAN2025"; EXSTDT_CHEMO2_INT=1893542400; output;
run;

data rawr.ds_eot;
  length subject $10 DSDECOD_EOT $30;
  subject="591-0114"; DSDECOD_EOT="COMPLETED"; output;
  subject="591-0306"; DSDECOD_EOT="ONGOING";   output;
run;

data rawr.dd;
  length subject $10 DDDTCOL $9;
  subject="591-0114"; DDDTCOL=""; output;
run;

data rawr.leuka;
  length subject $10 LEUKASTAT $3 LEUKADT_RAW $9;
  subject="591-0114"; LEUKASTAT="Yes"; LEUKADT_RAW="10DEC2024"; output;
  subject="591-0306"; LEUKASTAT="Yes"; LEUKADT_RAW="11DEC2024"; output;
  subject="591-0409"; LEUKASTAT="Yes"; LEUKADT_RAW="12DEC2024"; output;
run;
