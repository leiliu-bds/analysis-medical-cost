options obs=100;   /* cap input rows for the captured run */

/* --------------------------------------------------------------------------
   Stand-in for the external MEPS h201 survey file.

   The chapter scripts read `meps.h201` via a LIBNAME that points at a local
   copy of the MEPS 2017 Full-Year Consolidated file (not redistributable and
   not part of this repo). This autoexec builds a small synthetic `h201`
   dataset with the same column names and types the DATA steps read, using a
   fixed seed so the captured run is deterministic. Swap this file for a
   LIBNAME to your own MEPS extract to reproduce the book's published numbers.
   -------------------------------------------------------------------------- */
data h201;
    call streaminit(20240117);
    length DUPERSID $12 FAMIDYR $2;
    do _i = 1 to 400;
        DUID     = 10000 + _i;
        FAMIDYR  = put(mod(_i,3)+1, z2.);
        DUPERSID = cats(put(DUID, z5.), FAMIDYR);
        AGE17X   = 18 + int(rand('uniform')*67);            /* 18..85 */
        SEX      = 1 + (rand('uniform') < 0.52);            /* 1 male, 2 female */
        RACETHX  = 1 + int(rand('uniform')*5);              /* 1..5 */
        REGION17 = 1 + int(rand('uniform')*4);              /* 1..4 */
        array cx {11} HIBPDX CHDDX STRKDX EMPHDX CHBRON31 CHOLDX CANCERDX DIABDX JTPAIN31 ARTHDX ASTHDX;
        do _j = 1 to 11;
            _r = rand('uniform');
            if _r < 0.03 then cx{_j} = -1;                 /* invalid -> deleted by the scripts' edit checks */
            else cx{_j} = 1 + (rand('uniform') < 0.7);     /* 1 yes / 2 no, MEPS coding */
        end;
        IPDIS17  = (rand('uniform') < 0.12) * (1 + int(rand('uniform')*2));  /* 0,1,2 discharges */
        if rand('uniform') < 0.08 then TOTEXP17 = 0;       /* some zero-cost respondents */
        else TOTEXP17 = round(exp(6.5 + rand('normal')*1.3), 1);
        output;
    end;
    drop _i _j _r;
run;
