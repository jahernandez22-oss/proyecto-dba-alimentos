-- =============================================================================
-- escena_rendimiento.sql  ·  Demostración para el video y la defensa (se puede repetir)
-- El reporte mensual de ventas: ANTES (como lo dejó el proveedor) y DESPUÉS (consulta
-- reescrita + índices, y vista materializada). Solo lee: no cambia nada.
--
--   psql -h 127.0.0.1 -p 15432 -U postgres -d alimentos_erp -f escena_rendimiento.sql
--
-- Se corre DESPUÉS de 10_optimizacion.sql. Usa EXPLAIN ANALYZE: ejecuta la consulta de
-- verdad y muestra el plan con los tiempos reales.
-- =============================================================================
\encoding UTF8
\pset pager off
\set ON_ERROR_STOP on
SELECT to_char(date_trunc('month', now()) - interval '1 month', 'YYYY-MM')    AS mes,
       to_char(date_trunc('month', now()) - interval '1 month', 'YYYY-MM-DD') AS desde,
       to_char(date_trunc('month', now()), 'YYYY-MM-DD')                      AS hasta \gset
\echo 'Mes del reporte:' :mes

\echo ''
\echo '=== ANTES: el reporte del proveedor (filtro con to_char sobre la fecha) ==='
EXPLAIN (ANALYZE, COSTS OFF, BUFFERS OFF)
SELECT s.nombre AS sucursal, p.categoria, count(DISTINCT f.id) AS facturas, sum(d.cantidad) AS piezas, sum(d.importe) AS venta
FROM erp.facturas f
JOIN erp.detalle_factura d ON d.factura_id = f.id
JOIN erp.productos p ON p.id = d.producto_id
JOIN erp.sucursales s ON s.id = f.sucursal_id
WHERE to_char(f.fecha, 'YYYY-MM') = :'mes' AND f.estado <> 'CANCELADA'
GROUP BY s.nombre, p.categoria ORDER BY venta DESC;

\echo ''
\echo '=== DESPUÉS 1: la misma consulta con rango de fechas (ahora sí usa los índices) ==='
EXPLAIN (ANALYZE, COSTS OFF, BUFFERS OFF)
SELECT s.nombre AS sucursal, p.categoria, count(DISTINCT f.id) AS facturas, sum(d.cantidad) AS piezas, sum(d.importe) AS venta
FROM erp.facturas f
JOIN erp.detalle_factura d ON d.factura_id = f.id
JOIN erp.productos p ON p.id = d.producto_id
JOIN erp.sucursales s ON s.id = f.sucursal_id
WHERE f.fecha >= :'desde' AND f.fecha < :'hasta' AND f.estado <> 'CANCELADA'
GROUP BY s.nombre, p.categoria ORDER BY venta DESC;

\echo ''
\echo '=== DESPUÉS 2: el reporte leyendo la vista materializada ==='
EXPLAIN (ANALYZE, COSTS OFF, BUFFERS OFF)
SELECT sucursal, categoria, facturas, piezas, venta
FROM reportes.mv_ventas_mensuales WHERE mes = :'desde'::date ORDER BY venta DESC;

\echo ''
\echo '=== Mismo resultado que el reporte original (las 5 primeras filas) ==='
SELECT sucursal, categoria, facturas, venta
FROM reportes.mv_ventas_mensuales WHERE mes = :'desde'::date ORDER BY venta DESC LIMIT 5;
