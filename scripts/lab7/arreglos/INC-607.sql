WHENEVER SQLERROR EXIT FAILURE ROLLBACK
ALTER SESSION SET CONTAINER = FREEPDB1;
SET SERVEROUTPUT ON
DECLARE n PLS_INTEGER;
BEGIN
  FOR p IN (SELECT sql_handle, plan_name FROM dba_sql_plan_baselines
            WHERE sql_text LIKE 'SELECT /* t6_inc607_historial */%'
              AND enabled='YES' AND fixed='YES') LOOP
    n := DBMS_SPM.ALTER_SQL_PLAN_BASELINE(p.sql_handle,p.plan_name,'ENABLED','NO');
    DBMS_OUTPUT.PUT_LINE(p.plan_name || ': planes modificados=' || n);
  END LOOP;
END;
/
EXIT
