-- =============================================================================
-- escena_auditor.sql  ·  Demostración para el video y la defensa (se puede repetir)
-- El auditor de TI responde la pregunta del caso: "¿quién cambió los precios?".
-- Solo puede LEER la bitácora: no puede borrarla ni alterarla.
--
--   psql "host=192.168.56.10 port=15432 dbname=alimentos_erp user=auditor_ti sslmode=require" -f escena_auditor.sql
-- =============================================================================
\encoding UTF8
\pset pager off
\set ON_ERROR_STOP off

\echo ''
\echo '=== 1. ¿Quién cambió los precios de exportación? (los 4 cambios más recientes) ==='
SELECT to_char(momento, 'YYYY-MM-DD HH24:MI:SS') AS momento, usuario_bd, usuario_app,
       ip_cliente, aplicacion, sku, exportacion_antes AS antes, exportacion_despues AS despues
FROM auditoria.v_cambios_precio ORDER BY momento DESC LIMIT 4;

\echo ''
\echo '=== 2. El auditor intenta borrar la evidencia (debe fallar) ==='
DELETE FROM auditoria.bitacora_cambios;

\echo ''
\echo '=== 3. Y tampoco puede leer datos del negocio (debe fallar) ==='
SELECT * FROM erp.facturas LIMIT 1;
