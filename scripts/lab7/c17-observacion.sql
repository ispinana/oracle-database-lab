-- C17: instrumentación de dos cursores en FREEPDB1 durante el reintento.
-- Llamada: @c17-observacion.sql activar | retirar
-- Usado en E053 tras comprobar que ninguno estaba retenido ni registrado en DBA_HIST_COLORED_SQL.
WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
DECLARE
  modo VARCHAR2(12) := LOWER('&1');
BEGIN
  IF modo = 'activar' THEN
    FOR n IN 1..2 LOOP
      t6.app.buscar_cp_v1(30001+n);
      t6.app.buscar_cp_v2(TO_CHAR(30001+n));
    END LOOP;
    ROLLBACK;
    FOR c IN (SELECT sql_id,address,hash_value FROM v$sqlarea
              WHERE sql_text LIKE 'SELECT /*+ t6_cp_v1 */%' OR sql_text LIKE 'SELECT /*+ t6_cp_v2 */%') LOOP
      DBMS_SHARED_POOL.KEEP(RAWTOHEX(c.address)||','||c.hash_value,'C');
      DBMS_WORKLOAD_REPOSITORY.ADD_COLORED_SQL(c.sql_id);
    END LOOP;
  ELSIF modo = 'retirar' THEN
    FOR c IN (SELECT address,hash_value FROM v$sqlarea WHERE sql_id IN ('0dbx7196jdajy','53mx77snb43uw') AND kept_versions>0) LOOP
      DBMS_SHARED_POOL.UNKEEP(RAWTOHEX(c.address)||','||c.hash_value,'C');
    END LOOP;
    DBMS_WORKLOAD_REPOSITORY.REMOVE_COLORED_SQL('0dbx7196jdajy');
    DBMS_WORKLOAD_REPOSITORY.REMOVE_COLORED_SQL('53mx77snb43uw');
  ELSE
    RAISE_APPLICATION_ERROR(-20001,'Usa activar o retirar.');
  END IF;
END;
/
EXIT
