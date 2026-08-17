/* Derived from IWRS_RECONCILIATION_AB15003.sas (dadi-abel/Reconciliation-des-donees)
   Original source (lines 21-42):

     DATA IFC;
        SET AB15003.rep_ifc_dm;
        FORMAT Year_Birth_D 10.;
        Year_Birth = scan(DOB,3,'-');
        Year_Birth_D = input (Year_Birth, 10.);
        DOB_COMPRES = compress(DOB,'-');
        Date_Birth = input (DOB_COMPRES, date9.);
        FORMAT Date_Birth date9.;
        DROP DOB_COMPRES;
     RUN;

     PROC SQL;
        CREATE TABLE IFC1 AS
        SELECT a.SITEID, a.SUBJID, a.SEX, a.Date_Birth,
                case WHEN Year_Birth_D <> . THEN Year_Birth_D
                     WHEN BRTHYY <> . THEN BRTHYY
                end AS YEAR_BTH
        FROM IFC a
        ORDER BY SUBJID;
     QUIT;

   AB15003.rep_ifc_dm is an external clinical-data-management extract read
   through a LIBNAME that's commented out in the original script (line 3) --
   never defined in the repo. This bundle stands up the same column shape
   (SITEID, SUBJID, SEX, DOB, BRTHYY) with representative rows via DATALINES
   and runs the DOB-parsing DATA step and the year-of-birth coalesce PROC SQL
   unmodified. DOB is DD-MON-YYYY (e.g. 03-NOV-1987), matching what
   scan(DOB,3,'-') / compress(DOB,'-') + date9. expect: token 3 is the year,
   and stripping the dashes from "03-NOV-1987" yields "03NOV1987", which
   date9. parses directly. */

DATA IFC_SRC;
	LENGTH SITEID $10 SUBJID $15 SEX $1 DOB $11;
	INPUT SITEID $ SUBJID $ SEX $ DOB $ BRTHYY;
	DATALINES;
C001 AB15003-0007 M 03-NOV-1987 .
C002 AB15003-0012 F 19-FEB-1975 .
C003 AB15003-0021 F . 1963
C001 AB15003-0002 M 05-AUG-1990 .
;
RUN;

DATA IFC;
	SET IFC_SRC;
	FORMAT Year_Birth_D 10.;
	Year_Birth = scan(DOB,3,'-');
	Year_Birth_D = input (Year_Birth, 10.);/*TRANSFORME YEAR OF BIRTH TO NUMERIC FORM*/
	DOB_COMPRES = compress(DOB,'-');/*REMOVE THE ASH*/
	Date_Birth = input (DOB_COMPRES, date9.);
	FORMAT Date_Birth date9.;
	DROP DOB_COMPRES;
RUN;

/*CREATE A VARIABLE YEAR OF BIRTH FROM TWO VARIABLES CONTAINING YEARS OF BIRTH FROM THE IFC TABLE*/
PROC SQL;
	CREATE TABLE IFC1 AS
	SELECT a.SITEID, a.SUBJID, a.SEX, a.Date_Birth,
	                        case        WHEN Year_Birth_D <> . THEN Year_Birth_D
	                                    WHEN BRTHYY <> . THEN BRTHYY
	                        end AS YEAR_BTH
	FROM IFC a
	ORDER BY SUBJID; /*SORT THE DATASET*/
QUIT;

PROC PRINT DATA=IFC1 NOOBS; RUN;
