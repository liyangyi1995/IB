/* jenner-check bundle setup for t_aesi.sas */
options obs=100;  /* cap input rows for the captured run */

/* Upstream `rawr`/`tfldata` librefs (study data share, S:\...) redirected to
   WORK; mock raw datasets below supply the columns the AESI (CRS/ICANS)
   program reads. Subjects match the program's hard-coded ex_add roster so the
   safety-population merge retains them, and the AE dates sit inside the
   [treatment start, +90d] window the program requires. */
libname rawr  (work);
libname tfldata (work);

data rawr.ds_elig;
  length subject $10 DSCAR_ELIG $40 DSCAR2_ELIG $120;
  subject="591-0114"; DSCAR_ELIG="CAR T Naive"; DSCAR2_ELIG=""; output;
  subject="591-0306"; DSCAR_ELIG=""; DSCAR2_ELIG="Refractory disease or relapse within one year of first line therapy (second line)"; output;
run;

data rawr.ex;
  length subject $10 EXSTDT_RAW $9;
  subject="591-0114"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0115"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0116"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0306"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0409"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0410"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0525"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-0527"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
  subject="591-2006"; EXDOSE=100; EXSTDT_RAW="01JAN2025"; output;
run;

data rawr.cm_therpst;
  length subject $10 CMSTDT_RAW $9;
  subject="591-0114"; CMSTDT_RAW="20MAR2025"; output;
  subject="591-0306"; CMSTDT_RAW="25MAR2025"; output;
run;

/* CRS and ICANS adverse events within the post-treatment window. */
data rawr.ae;
  length subject $10 AETERM $60 AETERM_PT $60 AESTDT_RAW $9 AEENDT_RAW $9 AESEV_STD $12 AEOUT $20;
  subject="591-0114"; AETERM="CRS";   AETERM_PT="Cytokine release syndrome"; AESTDT_RAW="04JAN2025"; AEENDT_RAW="07JAN2025"; AESEV_STD="Grade 2"; AEOUT="Recovered"; output;
  subject="591-0114"; AETERM="ICANS"; AETERM_PT="Immune effector cell-associated neurotoxicity syndrome"; AESTDT_RAW="06JAN2025"; AEENDT_RAW="10JAN2025"; AESEV_STD="Grade 3"; AEOUT="Recovered"; output;
  subject="591-0115"; AETERM="CRS";   AETERM_PT="Cytokine release syndrome"; AESTDT_RAW="05JAN2025"; AEENDT_RAW="08JAN2025"; AESEV_STD="Grade 3"; AEOUT="Recovered"; output;
  subject="591-0116"; AETERM="ICANS"; AETERM_PT="Immune effector cell-associated neurotoxicity syndrome"; AESTDT_RAW="07JAN2025"; AEENDT_RAW="12JAN2025"; AESEV_STD="Grade 2"; AEOUT="Recovered"; output;
  subject="591-0306"; AETERM="CRS";   AETERM_PT="Cytokine release syndrome"; AESTDT_RAW="03JAN2025"; AEENDT_RAW="05JAN2025"; AESEV_STD="Grade 4"; AEOUT="Recovered"; output;
  subject="591-0409"; AETERM="ICANS"; AETERM_PT="Immune effector cell-associated neurotoxicity syndrome"; AESTDT_RAW="08JAN2025"; AEENDT_RAW="15JAN2025"; AESEV_STD="Grade 3"; AEOUT="Recovered"; output;
  subject="591-0525"; AETERM="CRS";   AETERM_PT="Cytokine release syndrome"; AESTDT_RAW="04JAN2025"; AEENDT_RAW="06JAN2025"; AESEV_STD="Grade 2"; AEOUT="Recovered"; output;
run;
