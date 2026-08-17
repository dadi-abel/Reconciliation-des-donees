/* Derived from IWRS_RECONCILIATION_AB15003.sas (dadi-abel/Reconciliation-des-donees)
   Original source (lines 237-261), the BMI reconciliation block:

     PROC SQL;
        CREATE TABLE TAB_BMI AS
        SELECT Country_name,Visit, Center_number, Patient_number, Findings_name, Findings_value,BMI
        FROM NEWDATA
        WHERE Findings_name = "bmi" AND Visit = "RANDOMISATION";
     QUIT;

     DATA TAB_BMI_C ;
        SET TAB_BMI;
        Findings_value1 = INPUT(TRANWRD(Findings_value,',','.'),COMMA5.);
     RUN;

     PROC SQL;
        CREATE TABLE TAB_BMI_1 AS
        SELECT DISTINCT Country_name, Center_number, Patient_number, Findings_name, Findings_value1,BMI,
                case WHEN (Findings_value1 BETWEEN (BMI-1) AND (BMI+1)) THEN "COHERENT"
                     WHEN Findings_value1 <>. AND BMI =. THEN ""
                     WHEN (Findings_value1 NOT BETWEEN (BMI-1) AND (BMI+1)) THEN "INCOHERENT"
                end AS TEST_BMI
        FROM TAB_BMI_C
        ORDER BY Patient_number;
     QUIT;

   Same NEWDATA dependency as the WEIGHT block (see t003_reconciliation_weight)
   -- this bundle mocks the columns the BMI block reads (Country_name, Visit,
   Center_number, Patient_number, Findings_name, Findings_value, BMI) with
   representative rows and runs the reconciliation logic unmodified. Unlike
   the WEIGHT block's NLNUM10.2 + SCAN parse, this block converts the
   French-locale comma decimal with TRANWRD + COMMA5. -- a genuinely
   different numeric-parsing technique from the same script, which is why
   it's a separate bundle rather than a duplicate of t003. */

DATA NEWDATA;
	LENGTH Country_name $20 Center_number $10 Patient_number $15 Visit $20 Findings_name $20 Findings_value $30;
	INPUT Country_name $ Center_number $ Patient_number $ Visit $ Findings_name $ Findings_value $ BMI;
	DATALINES;
France C001 AB15003-0007 RANDOMISATION bmi 23,1 23.4
Belgium C002 AB15003-0012 RANDOMISATION bmi 21,0 26.0
Germany C003 AB15003-0021 RANDOMISATION bmi 27,4 .
France C001 AB15003-0002 RANDOMISATION bmi 25,6 25.9
;
RUN;

PROC SQL;
	CREATE TABLE TAB_BMI AS
	SELECT Country_name,Visit, Center_number, Patient_number, Findings_name, Findings_value,BMI
	FROM NEWDATA
	WHERE Findings_name = "bmi" AND Visit = "RANDOMISATION";
QUIT;

DATA TAB_BMI_C ;
	SET TAB_BMI;
	Findings_value1 = INPUT(TRANWRD(Findings_value,',','.'),COMMA5.);/*REPLACE LE COMMA BY A DIOT AND CONVERT TO NUMERIC*/
RUN;

PROC SQL;
	CREATE TABLE TAB_BMI_1 AS
	SELECT DISTINCT Country_name, Center_number, Patient_number, Findings_name, Findings_value1,BMI,
	                        case    WHEN (Findings_value1 BETWEEN (BMI-1) AND (BMI+1))
									THEN "COHERENT"
									WHEN Findings_value1 <>. AND BMI =.
									THEN ""
									WHEN (Findings_value1 NOT BETWEEN (BMI-1) AND (BMI+1))
									THEN "INCOHERENT"
	                        end AS TEST_BMI
	FROM TAB_BMI_C
	ORDER BY Patient_number;
QUIT;

PROC PRINT DATA=TAB_BMI_1 NOOBS; RUN;
