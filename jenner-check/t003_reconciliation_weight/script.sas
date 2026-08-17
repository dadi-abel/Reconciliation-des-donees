/* Derived from IWRS_RECONCILIATION_AB15003.sas (dadi-abel/Reconciliation-des-donees)
   Original source (lines 139-164), the WEIGHT reconciliation block:

     PROC SQL;
        CREATE TABLE TAB_WEIGHT AS
        SELECT Country_name,Visit, Center_number, Patient_number, Findings_name, Findings_value,WEIGHT
        FROM NEWDATA
        WHERE Findings_name = "weight" AND Visit = "RANDOMISATION";
     QUIT;

     DATA TAB_WEIGHT_C ;
        SET TAB_WEIGHT;
        Findings_value1 = INPUT(( SCAN(Findings_value,1,',')),NLNUM10.2);
     RUN;

     PROC SQL;
        CREATE TABLE TAB_WEIGHT1 AS
        SELECT DISTINCT Country_name, Center_number, Patient_number, Findings_name, Findings_value1,WEIGHT,
                case WHEN (Findings_value1 BETWEEN (WEIGHT-1) AND (WEIGHT+1)) THEN "COHERENT"
                     WHEN Findings_value1 <>. AND WEIGHT =. THEN ""
                     WHEN (Findings_value1 NOT BETWEEN (WEIGHT-1) AND (WEIGHT+1)) THEN "INCOHERENT"
                end AS TEST_WEIGHT
        FROM TAB_WEIGHT_C
        ORDER BY Patient_number;
     QUIT;

   NEWDATA in the original is built by merging seven upstream extracts
   (IWRS, IFC1, REP_VS, REP_PRURITUS, REP_HAMD, REP_FSS, REP_FLUSHES) that
   live outside this repo (either an external Excel share or the AB15003
   library, whose LIBNAME is commented out at line 3). This bundle mocks the
   handful of NEWDATA columns the WEIGHT block actually reads
   (Country_name, Visit, Center_number, Patient_number, Findings_name,
   Findings_value, WEIGHT) with representative rows -- one coherent match,
   one out-of-tolerance mismatch, one IWRS-only row with no CRF weight -- and
   runs the reconciliation logic unmodified, including the French-locale
   comma-decimal parse via NLNUM10.2. */

DATA NEWDATA;
	LENGTH Country_name $20 Center_number $10 Patient_number $15 Visit $20 Findings_name $20 Findings_value $30;
	INPUT Country_name $ Center_number $ Patient_number $ Visit $ Findings_name $ Findings_value $ WEIGHT;
	DATALINES;
France C001 AB15003-0007 RANDOMISATION weight 68,5 68.9
Belgium C002 AB15003-0012 RANDOMISATION weight 54,2 60.0
Germany C003 AB15003-0021 RANDOMISATION weight 91,0 .
France C001 AB15003-0002 RANDOMISATION weight 77,3 77.0
;
RUN;

PROC SQL;
	CREATE TABLE TAB_WEIGHT AS
	SELECT Country_name,Visit, Center_number, Patient_number, Findings_name, Findings_value,WEIGHT
	FROM NEWDATA
	WHERE Findings_name = "weight" AND Visit = "RANDOMISATION";
QUIT;

/*CONVERTING THE WEIGHT INTO INTEGER*/
DATA TAB_WEIGHT_C ;
	SET TAB_WEIGHT;
	Findings_value1 = INPUT(( SCAN(Findings_value,1,',')),NLNUM10.2);
RUN;

PROC SQL;
	CREATE TABLE TAB_WEIGHT1 AS
	SELECT DISTINCT Country_name, Center_number, Patient_number, Findings_name, Findings_value1,WEIGHT,
	                        case    WHEN (Findings_value1 BETWEEN (WEIGHT-1) AND (WEIGHT+1))
									THEN "COHERENT"
									WHEN Findings_value1 <>. AND WEIGHT =.
									THEN ""
									WHEN (Findings_value1 NOT BETWEEN (WEIGHT-1) AND (WEIGHT+1))
									THEN "INCOHERENT"
	                        end AS TEST_WEIGHT
	FROM TAB_WEIGHT_C
	ORDER BY Patient_number;
QUIT;

PROC PRINT DATA=TAB_WEIGHT1 NOOBS; RUN;
