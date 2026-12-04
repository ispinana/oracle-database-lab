# Laboratorio 7 · Resultados de ejecución · E053

Isabel S. Piñana Alonso · ispinana · Oracle Database Free, FREEPDB1.

Ficha técnica de apoyo. Los datos proceden de los archivos enlazados; la explicación y reflexión que se entreguen deben revisarse y redactarse personalmente.

## Parte B · C01 · Capacidad y colas

Compara las llamadas por segundo y el p95 de cada nivel de concurrencia. En la ley de Little se usa la latencia media en segundos. La espera resmgr:cpu quantum indica que una sesión lista para ejecutar espera su cuota de CPU. Aumentar la concurrencia solo compensa si el caudal adicional justifica la mayor cola. Con dos sesiones se alcanzaron 11,2 llamadas/s con p95 cercano a 218 ms; con ocho, 12,8 llamadas/s y casi 1,10 s de p95. Para esta carga convienen dos. ASH registró 233 de 345 muestras en resmgr:cpu quantum (67,5 %). Los tres productos X × R dan 1,0, 2,0 y 7,8 sesiones.

**Mediciones**

- 1 sesión(es): 6.28 llamadas/s; p95 204.11 ms; latencia media 155.58 ms.
- 2 sesión(es): 11.16 llamadas/s; p95 217.72 ms; latencia media 177.37 ms.
- 8 sesión(es): 12.79 llamadas/s; p95 1097.77 ms; latencia media 613.12 ms.
- Para Little, la fase observar usa el intervalo con precisión de fracciones de segundo.
[Consulta complementaria](lab7/evidencia/mediciones-complementarias.txt)
- entender: C01_N1 1 129 6.3 169.7 204.1
- entender: C01_N8 8 529 12.8 589.6 1097.8
- diagnosticar: C01_N8 resmgr:cpu quantum 233 67.5
- diagnosticar: C01_N8 ON CPU 112 32.5
- observar: C01_N1 1 6.3 155.6 1.0
- observar: C01_N2 2 11.2 177.4 2.0
- observar: C01_N8 8 12.8 613.1 7.8

**Comprobación del kit**

- OK Con 2 sesiones se atiende lo mismo que con 8: 11.2 frente a 12.8 llamadas/s
- OK La latencia p95 baja de 1098 ms a 218 ms (menos cola)
- OK Línea base del panel registrada en T6.LINEA_BASE (caso C01)

Evidencias: [provocar](lab7/evidencia/casos/20261204T165846Z_C01_provocar.txt) · [entender](lab7/evidencia/casos/20261204T165847Z_C01_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T165847Z_C01_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T165929Z_C01_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T165929Z_C01_validar.txt) · [observar](lab7/evidencia/casos/20261204T165930Z_C01_observar.txt)

## Parte C · C03 · Literales y variables de enlace

Las consultas con literales pueden compartir FORCE_MATCHING_SIGNATURE aunque tengan distintos SQL_ID. La variable de enlace deja estable la sentencia y permite reutilizar su cursor. FORCE reduce análisis a corto plazo, pero el cambio de sesión afecta a otras sentencias y no corrige cómo la aplicación construye el SQL. En las tres tandas de 5.000 fichas, literal: 5.063 análisis completos y 3.820 ms; bind: 28 y 160 ms; FORCE: 28 y 240 ms.

**Mediciones**

- entender: LITERAL 5000 3820 3560 .764
- solucionar: BIND 5000 160 28 .032
- observar: FORCE 5000 240 28 .048

**Comprobación del kit**

- OK Hard parses: 28 con variables de enlace frente a 5063 con literales
- OK Tiempo total: 160 ms frente a 3820 ms
- OK Cursores en la shared pool: 1 con variables, 598 con literales (y los que ya expulsó)

Evidencias: [provocar](lab7/evidencia/casos/20261204T165935Z_C03_provocar.txt) · [entender](lab7/evidencia/casos/20261204T165936Z_C03_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T165937Z_C03_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T165938Z_C03_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T165939Z_C03_validar.txt) · [observar](lab7/evidencia/casos/20261204T165940Z_C03_observar.txt)

## Parte C · C04 · Desbordamiento a TEMP

El disparador de inicio de sesión imponía una política MANUAL y áreas de ordenación pequeñas. El TOP 100 permite descartar filas durante la ordenación; el informe completo puede necesitar escribir pasadas en TEMP. Los bloques y tiempos comparan dos cambios: la política de memoria y el volumen de salida. El informe heredado procesó un millón de filas en 1.860 ms: 5.456 bloques escritos y otros tantos leídos, con ONE PASS. Con política AUTO, el completo tardó 790 ms y la medición de la sesión registró cero bloques; el TOP 100 tardó 100 ms, con cero bloques y ejecución OPTIMAL.

**Mediciones**

- observar: LEGADO MANUAL 1000000 1860 5456 5456
- observar: AUTO_COMPLETO AUTO 1000000 790 0 0
- observar: AUTO_TOP100 AUTO 100 100 0 0
- observar: top100 SORT (v2) 0.0 OPTIMAL 1 0 0
- observar: completo SORT (v2) 48.0 1 PASS 0 1 0
- observar: completo SORT (v2) 63.7 OPTIMAL 1 0 0

**Comprobación del kit**

- OK Sin disparador heredado que fuerce WORKAREA_SIZE_POLICY = MANUAL
- OK El informe de 100 filas no toca TEMP (0 bloques)
- OK Tiempo: 100 ms frente a 1860 ms del informe heredado
- OK La ordenación del TOP 100 se resolvió en memoria (OPTIMAL)

Evidencias: [provocar](lab7/evidencia/casos/20261204T165943Z_C04_provocar.txt) · [entender](lab7/evidencia/casos/20261204T165944Z_C04_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T165945Z_C04_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T165947Z_C04_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T165948Z_C04_validar.txt) · [observar](lab7/evidencia/casos/20261204T165946Z_C04_observar.txt)

## Parte D · C07 · Plan estimado y plan real

La columna de código postal es de texto. Cuando el cliente entrega un número, Oracle aplica TO_NUMBER a la columna y pierde el acceso normal por el índice. EXPLAIN PLAN no reproduce necesariamente el tipo enviado por el cliente; DISPLAY_CURSOR permite ver el predicado del cursor ejecutado. El predicado fue filter(TO_NUMBER("CODIGO_POSTAL")=:B1). En V1 se midieron 5.227 lecturas y p95 de 72,7 ms. En V2, 95 lecturas y 0,6 ms.

**Mediciones**

- diagnosticar: 2 - filter(TO_NUMBER("CODIGO_POSTAL")=:B1)

**Comprobación del kit**

- OK V2 usa el índice IX_T6_PED_CP (INDEX RANGE SCAN)
- OK Lecturas por búsqueda: 95 frente a 5227
- OK Latencia p95 de la web: .6 ms frente a 72.7 ms

Evidencias: [provocar](lab7/evidencia/casos/20261204T165951Z_C07_provocar.txt) · [entender](lab7/evidencia/casos/20261204T165952Z_C07_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T165953Z_C07_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T165954Z_C07_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T165955Z_C07_validar.txt) · [observar](lab7/evidencia/casos/20261204T165956Z_C07_observar.txt)

## Parte D · C08 · Estimación de filas

Ciudad y comunidad están correlacionadas. Al multiplicar sus selectividades como si fueran independientes se infravalora el número de clientes. Se localiza el primer error importante siguiendo los operadores desde el acceso al índice hacia el filtro de CLIENTE. El grupo de columnas aporta la distribución conjunta. El acceso a CLIENTE por ROWID (operador 3) estimó 3 clientes y devolvió 56. En el operador 4, el índice ya estimaba 50 frente a 56. Con el grupo de columnas, la estimación conjunta subió a 50 para las mismas 56 filas.

**Mediciones**

- diagnosticar: |* 3 | TABLE ACCESS BY INDEX ROWID BATCHED| CLIENTE | 1 | 3 | 56 |00:00:00.01 | 58 | 0 |
- diagnosticar: |* 4 | INDEX RANGE SCAN | IX_T6_CLI_CIUDAD | 1 | 50 | 56 |00:00:00.01 | 2 | 0 |

**Comprobación del kit**

- OK Existe el grupo de columnas (CIUDAD, COMUNIDAD) en T6.CLIENTE
- OK La estimación de clientes es ahora 50 (reales: 56)
- OK Antes, la estimación era 3 (el error que había que encontrar)

Evidencias: [provocar](lab7/evidencia/casos/20261204T165958Z_C08_provocar.txt) · [entender](lab7/evidencia/casos/20261204T165959Z_C08_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T170000Z_C08_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T170001Z_C08_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T170002Z_C08_validar.txt) · [observar](lab7/evidencia/casos/20261204T170003Z_C08_observar.txt)

## Parte E · C12 · Estadísticas obsoletas

El optimizador eligió el join con la cardinalidad anterior a la carga. El trabajo automático puede llegar después de la primera consulta del negocio. Conviene que el dueño del proceso de carga recoja estadísticas al terminarla y verifique estimaciones, método de unión y lecturas. Antes, 100 filas estimadas frente a 200.100 reales. El NESTED LOOPS consumió 212.402 lecturas. Tras la recogida, 200.100 estimadas y reales, HASH JOIN y 5.923 lecturas.

**Mediciones**

- diagnosticar: | 4 | TABLE ACCESS FULL | CARRITO | 1 | 100 | 200K|00:00:00.01 | 707 |

**Comprobación del kit**

- OK Estadísticas de CARRITO al día: 200100 filas (reales 200100), STALE = NO
- OK Lecturas lógicas del informe: 5923 frente a 212402
- OK El informe usa ahora HASH JOIN

Evidencias: [provocar](lab7/evidencia/casos/20261204T170004Z_C12_provocar.txt) · [entender](lab7/evidencia/casos/20261204T170005Z_C12_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T170007Z_C12_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T170008Z_C12_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T170009Z_C12_validar.txt) · [observar](lab7/evidencia/casos/20261204T170010Z_C12_observar.txt)

## Parte E · C13 · Ciclo de estadísticas

Con PUBLISH=FALSE la recogida queda pendiente (DBA_TAB_PENDING_STATS). Una sesión la prueba con OPTIMIZER_USE_PENDING_STATISTICS. PUBLISH_PENDING_STATS publica; DBA_TAB_STATS_HISTORY conserva las fechas para RESTORE_TABLE_STATS. STATTYPE_LOCKED en DBA_TAB_STATISTICS acredita el bloqueo. ORA-20005 impide la recogida ordinaria; force=>TRUE requiere una decisión explícita.

**Mediciones**

- observar: ORA-20005: object statistics are locked (stattype = ALL)

**Comprobación del kit**

- OK Estimación de pedidos E: 185277 (reales 185277)
- OK ESTADO tiene histograma FREQUENCY
- OK No quedan estadísticas pendientes sin publicar
- OK La preferencia PUBLISH ha vuelto a TRUE

Evidencias: [provocar](lab7/evidencia/casos/20261204T170014Z_C13_provocar.txt) · [entender](lab7/evidencia/casos/20261204T170015Z_C13_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T170016Z_C13_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T170019Z_C13_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T170020Z_C13_validar.txt) · [observar](lab7/evidencia/casos/20261204T170024Z_C13_observar.txt)

## Parte E · C14 · Índice invisible

La prueba activó OPTIMIZER_USE_INVISIBLE_INDEXES en una sesión. Publicar el índice con VISIBLE abre su uso al resto. La visibilidad afecta a la elección del plan, pero el DML mantiene las entradas tanto en el índice invisible como en el visible; la comparación de redo mide ese coste. Las lecturas por apertura bajaron de 5.264 a 118. Para el mismo DML, se midieron 9.004 KB de redo sin mantener el índice y 10.402 KB con él tanto invisible como visible.

**Mediciones**

- observar: Redo de cambiar el canal de 20 000 pedidos: sin mantener el índice 9004 KB · índice INVISIBLE 10402 KB · índice VISIBLE 10402 KB

**Comprobación del kit**

- OK El índice IX_T6_C14_PEND existe, VISIBLE y VALID
- OK El panel publicado usa el índice nuevo
- OK Lecturas lógicas por apertura: 118 frente a 5264

Evidencias: [provocar](lab7/evidencia/casos/20261204T170025Z_C14_provocar.txt) · [entender](lab7/evidencia/casos/20261204T170026Z_C14_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T170027Z_C14_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T170030Z_C14_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T170031Z_C14_validar.txt) · [observar](lab7/evidencia/casos/20261204T170033Z_C14_observar.txt)

## Parte F · C17 · Diagnóstico con AWR y ASH

El SLI es el p95 de la búsqueda y el SLO exige menos de 20 ms. ASH muestra muestras de sesiones activas; AWR agrega deltas entre instantáneas y ADDM analiza el intervalo. Su cobertura depende de la duración y de la actividad. El predicado del plan real identifica la conversión de tipo; el cambio funcional fue pasar el código postal como texto. El diagnóstico ASH observó 571 muestras en CPU para 0dbx7196jdajy. ADDM destacó Top SQL Statements, Resource Manager CPU Throttling. En el primer intento, al tomar las instantáneas ya faltaban cursores para registrar la línea base. En la repetición se conservaron temporalmente los dos cursores y se solicitó a AWR capturar sus SQL_ID. La misma instrumentación cubrió V1 y V2 y se retiró al terminar.

**Mediciones**

- Instantáneas AWR: V1_INI = 7, V1_FIN = 8, V2_INI = 9, V2_FIN = 10
[Consulta complementaria](lab7/evidencia/mediciones-complementarias.txt)
- entender: V1_INI 7 17:07:05
- entender: V1_FIN 8 17:09:09

**Comprobación del kit**

- OK SLO de la búsqueda: p95 V2 = .43 ms (< 20) · antes 79.8 ms
- OK Capacidad con la misma carga: 36334 búsquedas frente a 4361
- OK AWR (deltas del intervalo): lecturas por ejecución 95 en V2 frente a 5257 en V1
- OK Línea base ANTES y DESPUES registradas (t6 base ver C17)
- OK La V2 usa el índice IX_T6_PED_CP

Evidencias: [provocar](lab7/evidencia/casos/20261204T170910Z_C17_provocar.txt) · [entender](lab7/evidencia/casos/20261204T170911Z_C17_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T170914Z_C17_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T170915Z_C17_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T171122Z_C17_validar.txt) · [observar](lab7/evidencia/casos/20261204T171122Z_C17_observar.txt)

## Parte F · C18 · Estabilidad con SPM

La línea base permite reproducir el plan aceptado aunque las estadísticas del martes sigan sin histograma. La evolución compara planes antes de aceptar un candidato. Conviene corregir la política de recogida de estadísticas que originó la regresión y comprobar el plan tras la siguiente carga. El lunes el plan 1767728868 requirió 219 lecturas/ejecución. El martes pasó a 2571571058 con 5.264 lecturas. SPM recuperó 1767728868 y registró 201 lecturas; el candidato falló el criterio de beneficio y permaneció sin aceptar.

**Mediciones**

- entender: LUNES 8hn59jfgw00y7 1767728868 20 219
- entender: MARTES 8hn59jfgw00y7 2571571058 20 5264
- solucionar: CON_SPM plan 1767728868 201 lecturas/ejecución 8 ms línea base: SQL_PLAN_0a27u7nan424ba00b9863
- observar: SQL_PLAN_0a27u7nan424ba00b9863 YES YES MANUAL-LOAD-FROM-AWR
- observar: SQL_PLAN_0a27u7nan424b95a18d93 YES NO AUTO-CAPTURE
- observar: SQL_PLAN_0a27u7nan424ba00b9863 YES YES MANUAL-LOAD-FROM-AWR
- observar: SQL_PLAN_0a27u7nan424b95a18d93 YES NO AUTO-CAPTURE

**Comprobación del kit**

- OK Hay una línea base ACEPTADA y ACTIVA para el informe
- OK El informe de la aplicación se ejecuta con la línea base
- OK Y eso SIN tocar las estadísticas del martes (ESTADO sigue sin histograma: NONE)
- OK Lecturas por ejecución con SPM: 201 frente a 5264 del plan del martes

Evidencias: [provocar](lab7/evidencia/casos/20261204T171134Z_C18_provocar.txt) · [entender](lab7/evidencia/casos/20261204T171135Z_C18_entender.txt) · [diagnosticar](lab7/evidencia/casos/20261204T171136Z_C18_diagnosticar.txt) · [solucionar](lab7/evidencia/casos/20261204T171138Z_C18_solucionar.txt) · [validar](lab7/evidencia/casos/20261204T171140Z_C18_validar.txt) · [observar](lab7/evidencia/casos/20261204T171142Z_C18_observar.txt)

## Parte G · Incidente 1 · INC-607

PB-3 y RB-4. El plan FULL fijado en SPM impedía usar el índice por cliente. Se deshabilitó solo el plan fijo de esa sentencia. Comparar planes y lecturas antes de fijar un plan.

[Diagnóstico](lab7/evidencia/incidentes/20261204T171144Z_INC-607_verificar.txt)

- OK    Incidente INC-607 roto para E053 (semilla 53) el 2026-12-04 17:11 · línea base FIXED de recorrido completo; cliente de prueba 6141
- FALLO No queda ninguna línea base FIXED activa para el historial
- FALLO El historial del cliente 6141 usa un índice por ID_CLIENTE
- FALLO Lecturas por historial (media de 3, incluye el primer análisis; el recorrido completo pasa de 5 000): 6158

[Verificación](lab7/evidencia/incidentes/20261204T171146Z_INC-607_verificar.txt)

- OK    Incidente INC-607 roto para E053 (semilla 53) el 2026-12-04 17:11 · línea base FIXED de recorrido completo; cliente de prueba 6141
- OK    No queda ninguna línea base FIXED activa para el historial
- OK    El historial del cliente 6141 usa un índice por ID_CLIENTE
- OK    Lecturas por historial (media de 3, incluye el primer análisis; el recorrido completo pasa de 5 000): 74

Órdenes aplicadas: [SQL de corrección](../../scripts/lab7/arreglos/INC-607.sql).

## Parte G · Incidente 2 · INC-611

PB-2 y RB-2. Faltaban estadísticas conjuntas de ciudad y comunidad. Se creó su extensión y se recogieron estadísticas de CLIENTE. Mantener la extensión y contrastar cardinalidades tras cargas.

[Diagnóstico](lab7/evidencia/incidentes/20261204T171148Z_INC-611_verificar.txt)

- OK    Incidente INC-611 roto para E053 (semilla 53) el 2026-12-04 17:11 · listado de Ciudad1109 / COM05
- FALLO Clientes estimados en Ciudad1109 / COM05: 3 (reales 55)
- FALLO Existe la extensión (CIUDAD, COMUNIDAD) con estadísticas

[Verificación](lab7/evidencia/incidentes/20261204T171150Z_INC-611_verificar.txt)

- OK    Incidente INC-611 roto para E053 (semilla 53) el 2026-12-04 17:11 · listado de Ciudad1109 / COM05
- OK    Clientes estimados en Ciudad1109 / COM05: 50 (reales 55)
- OK    Existe la extensión (CIUDAD, COMUNIDAD) con estadísticas

Órdenes aplicadas: [SQL de corrección](../../scripts/lab7/arreglos/INC-611.sql).

## Parte G · Incidente 3 · INC-612

PB-5 y RB-3. La búsqueda aplica UPPER al correo. Se creó un índice basado en UPPER(email) compatible con el predicado. Probar INVISIBLE antes de borrar un índice y revisar su uso durante un período representativo.

[Diagnóstico](lab7/evidencia/incidentes/20261204T171152Z_INC-612_verificar.txt)

- OK    Incidente INC-612 roto para E053 (semilla 53) el 2026-12-04 17:11 · correo de prueba Cliente43983@TiendaSur.es
- FALLO CLIENTE tiene un índice basado en función
- FALLO La búsqueda por correo va por índice (no recorre CLIENTE entera)
- FALLO Lecturas de la búsqueda por correo: 1426

[Verificación](lab7/evidencia/incidentes/20261204T171154Z_INC-612_verificar.txt)

- OK    Incidente INC-612 roto para E053 (semilla 53) el 2026-12-04 17:11 · correo de prueba Cliente43983@TiendaSur.es
- OK    CLIENTE tiene un índice basado en función
- OK    La búsqueda por correo va por índice (no recorre CLIENTE entera)
- OK    Lecturas de la búsqueda por correo: 177

Órdenes aplicadas: [SQL de corrección](../../scripts/lab7/arreglos/INC-612.sql).

## Parte H · Reflexión

C07 ofrece un ejemplo de mejora de bajo riesgo: corregir el tipo del parámetro redujo 5.227 lecturas a 95 por búsqueda (unas 55 veces menos), manteniendo la consulta y el índice existente. El p95 cayó de 72,7 a 0,6 ms. En C14 también bajaron las lecturas, pero mantener el índice elevó el redo. Estos son los datos para fundamentar la elección personal. No se ejecutó un caso adicional opcional.
