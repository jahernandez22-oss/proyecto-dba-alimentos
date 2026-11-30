-- =============================================================================
-- escena_app_ventas.sql  ·  Demostración para el video y la defensa (se puede repetir)
-- La aplicación de ventas se conecta DESDE EL SERVIDOR DE APLICACIONES (el anfitrión,
-- 192.168.56.1) con su propio rol, cifrado, y con privilegio mínimo.
-- Además provoca un cambio de precio de exportación, como el del caso, para que el
-- auditor lo encuentre después (escena_auditor.sql). El precio se deja como estaba.
--
--   psql "host=192.168.56.10 port=15432 dbname=alimentos_erp user=app_ventas sslmode=require" -f escena_app_ventas.sql
--
-- Nada de esto modifica datos de forma permanente: lo prohibido falla y se revierte.
-- =============================================================================
\encoding UTF8
\pset pager off
\set ON_ERROR_STOP off

\echo ''
\echo '=== 1. ¿Quién soy y desde dónde me conecto? ==='
SELECT current_user AS usuario, inet_client_addr() AS desde_ip,
       (SELECT ssl FROM pg_stat_ssl WHERE pid = pg_backend_pid()) AS cifrado_tls,
       (SELECT rolsuper FROM pg_roles WHERE rolname = current_user) AS es_superusuario;

\echo ''
\echo '=== 2. Lo que SÍ puedo ver: clientes y tarjetas ENMASCARADOS ==='
SELECT razon_social, rfc, telefono, email FROM erp.v_clientes_enmascarados ORDER BY id LIMIT 3;
SELECT titular, marca, tarjeta, vencimiento FROM seguridad.v_tarjetas_vip_enmascaradas ORDER BY id LIMIT 3;

\echo ''
\echo '=== 3. Lo que NO puedo (cada intento debe responder: permission denied / must be owner) ==='
\echo '--- 3a. Leer las tarjetas sin enmascarar'
SELECT * FROM seguridad.tarjetas_vip LIMIT 1;
\echo '--- 3b. Leer los salarios de la nómina'
SELECT salario_cifrado FROM nomina.empleados LIMIT 1;
\echo '--- 3c. Leer los hashes de contraseña de los usuarios'
SELECT password_hash FROM seguridad.usuarios_sistema LIMIT 1;
\echo '--- 3d. Borrar facturas'
BEGIN;
DELETE FROM erp.facturas WHERE id = 1;
ROLLBACK;
\echo '--- 3e. Borrar una tabla completa'
BEGIN;
DROP TABLE erp.productos;
ROLLBACK;
\echo '--- 3f. Ejecutar un comando de Windows (el "efecto root" del prototipo)'
COPY (SELECT 1) TO PROGRAM 'whoami';

\echo ''
\echo '=== 4. Cambio de precio de exportación, igual que el incidente del caso ==='
SET application_name = 'erp-backoffice';
SET alimentos.usuario_app = 'usuario_demo';
SELECT precio_exportacion AS precio_original FROM erp.productos WHERE sku = 'ADV-0004' \gset
SELECT sku, nombre, precio_exportacion AS antes FROM erp.productos WHERE sku = 'ADV-0004';
UPDATE erp.productos SET precio_exportacion = round(precio_exportacion * 0.5, 2) WHERE sku = 'ADV-0004';
SELECT sku, nombre, precio_exportacion AS despues FROM erp.productos WHERE sku = 'ADV-0004';
\echo '--- Se deja el precio como estaba (también queda registrado)'
UPDATE erp.productos SET precio_exportacion = :precio_original WHERE sku = 'ADV-0004';
\echo ''
\echo 'Listo. Ahora el auditor revisa la bitácora: escena_auditor.sql'
