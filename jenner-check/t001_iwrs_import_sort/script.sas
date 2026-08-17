/* Derived from IWRS_RECONCILIATION_AB15003.sas (dadi-abel/Reconciliation-des-donees)
   Original source (lines 6-16):

     LIBNAME xls EXCEL "H:\AB15003\01_Data Bases\02_IWRS\AB15003_Patients information Copy.xls" ;
     DATA IWRS;
        SET xls."Patients information - Detail$"n;
     RUN;
     PROC SORT DATA=IWRS OUT= IWRS; BY Patient_number; RUN;
     DATA IWRS;
        SET IWRS;
        Findings_value = input (Findings_value, $15.);
     RUN;

   The original reads the IWRS ("Patients information") sheet through the
   EXCEL libname engine from a hardcoded Windows share path. That engine and
   that path can't run outside the author's machine, so this bundle stands up
   the same column shape (Country_name, Center_number, Patient_number, Visit,
   Findings_name, Findings_value) with representative rows via DATALINES and
   runs the exact SORT + Findings_value re-cast logic that follows the import
   unmodified. */

DATA IWRS;
	INFILE DATALINES DSD DLM='|' MISSOVER;
	LENGTH Country_name $20 Center_number $10 Patient_number $15 Visit $20 Findings_name $20 Findings_value $30;
	INPUT Country_name $ Center_number $ Patient_number $ Visit $ Findings_name $ Findings_value $;
	DATALINES;
France|C001|AB15003-0007|RANDOMISATION|weight|68,5
France|C001|AB15003-0007|RANDOMISATION|height|1,72
France|C001|AB15003-0007|RANDOMISATION|gender|M
Belgium|C002|AB15003-0012|RANDOMISATION|weight|54,2
Belgium|C002|AB15003-0012|RANDOMISATION|height|1,60
Belgium|C002|AB15003-0012|RANDOMISATION|gender|F
Belgium|C002|AB15003-0012|RANDOMISATION|birthdate|1987-11-03
Germany|C003|AB15003-0021|RANDOMISATION|weight|91
Germany|C003|AB15003-0021|RANDOMISATION|bmi|27,4
France|C001|AB15003-0002|RANDOMISATION|birthdate|1975-02-19
;
RUN;

PROC SORT DATA=IWRS OUT=IWRS; BY Patient_number; RUN;

DATA IWRS;
	SET IWRS;
	Findings_value = input (Findings_value, $15.);/*TRANSFORME YEAR OF BIRTH TO NUMERIC FORM*/
RUN;

PROC PRINT DATA=IWRS NOOBS; RUN;
