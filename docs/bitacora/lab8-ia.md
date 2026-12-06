He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 8 · E053

## Entrada 1

- **Herramienta:** Codex.
- **Prompt (literal, copiado tal cual):**
```text
Haz el mismo proceso, ahora con esta última tarea, trabajando sobre esta ruta: C:\Users\Belshu\Documents\Universidad\Año 4\Primer cuatri\ABD\lab8
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** incidentes-E053.sh, preparado fuera del repositorio para la parte D. Los guiones de casos y el verificador proceden del kit docente.
- **Dónde lo usé (parte, script o pregunta):** preparación de la rama y del entorno, ejecución de los casos, diagnóstico de los incidentes asignados y comprobación de evidencias.
- **Propósito (para qué lo necesitaba):** preparar la práctica en mi equipo y disponer de los comandos para revisar las mediciones y entregar el PR.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):**
- **Evidencia de ejecución (archivo de docs/bitacora/lab8/evidencia con mi cabecera):** docs/bitacora/lab8/evidencia/incidentes/20261206T115210Z_INC-804_verificar.txt

### Guion de la parte D usado en esta ejecución

```bash
#!/usr/bin/env bash
# Ejecutar en la raíz del repo, después de C15. Ambas operaciones requieren el banco U8.
set -eu
export CONT_NAME=abd-lab8-e053
source scripts/t8/_comun.sh
run_inc() { bash scripts/t8/incidente.sh "$@"; }
run_inc INC-801 romper
bash scripts/t8/t8.sh bloqueos
sid=$(num "SELECT sid FROM v\$session WHERE username='U8' AND module='INC-801' AND action='pantalla' AND sid IN (SELECT blocking_session FROM v\$session WHERE module='INC-801');")
[[ "$sid" =~ ^[0-9]+$ ]]
bash scripts/t8/t8.sh matar "$sid"
printf '%s\n' 'ALTER SYSTEM SET max_idle_blocker_time=5;' 'SELECT 1 FROM dual;' | dba
sleep 3
run_inc INC-801 verificar
run_inc INC-804 romper
bash scripts/t8/t8.sh undo
# Verificar antes permite comprobar el síntoma con la carga del kit.
run_inc INC-804 verificar || test "$?" = 3
sesion DBA "/ as sysdba" <<'SQL'
DECLARE
  fichero VARCHAR2(512);
BEGIN
  SELECT file_name INTO fichero FROM dba_data_files WHERE tablespace_name='UNDO_L8';
  EXECUTE IMMEDIATE 'ALTER DATABASE DATAFILE ' || DBMS_ASSERT.ENQUOTE_LITERAL(fichero) || ' RESIZE 200M';
  EXECUTE IMMEDIATE 'ALTER DATABASE DATAFILE ' || DBMS_ASSERT.ENQUOTE_LITERAL(fichero) || ' AUTOEXTEND ON NEXT 50M MAXSIZE 2G';
END;
/
ALTER SYSTEM SET undo_retention=1980;
SQL
run_inc INC-804 verificar
```
