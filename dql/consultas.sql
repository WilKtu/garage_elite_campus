-- =========================================================
-- Garage Elite Campus
-- Consultas de reporte (DQL)
-- =========================================================

USE campuslands_mysql;

-- ---------------------------------------------------------
-- 1) Listado de citas pendientes ordenadas por fecha mas cercana
-- ---------------------------------------------------------
SELECT
    c.id AS cita_id, cli.nombre AS cliente,
    v.marca AS vehiculo, s.nombre AS servicio,
    m.nombre AS mecanico, c.fecha_programada,
    c.precio_final
FROM citas_servicio c
INNER JOIN vehiculos v  ON v.id  = c.vehiculo_id
INNER JOIN clientes cli ON cli.id = v.cliente_id
INNER JOIN servicios s  ON s.id  = c.servicio_id
INNER JOIN mecanicos m  ON m.id  = c.mecanico_id
WHERE c.estado = 'pendiente'
ORDER BY c.fecha_programada ASC;

-- ---------------------------------------------------------
-- 2) Total estimado por estado de cita
-- ---------------------------------------------------------
SELECT
    estado,
    COUNT(*) AS cantidad_citas,
    SUM(precio_final) AS total_estimado
FROM citas_servicio
GROUP BY estado
ORDER BY total_estimado DESC;

-- ---------------------------------------------------------
-- 3) Ranking de mecanicos por cantidad de citas atendidas
-- ---------------------------------------------------------
SELECT
    m.nombre AS mecanico,
    m.especialidad,
    COUNT(c.id) AS citas_atendidas
FROM mecanicos m
LEFT JOIN citas_servicio c ON c.mecanico_id = m.id
GROUP BY m.id, m.nombre, m.especialidad
ORDER BY citas_atendidas DESC;

-- ---------------------------------------------------------
-- 4) Vehiculos con mas de una cita registrada
-- ---------------------------------------------------------
SELECT
    v.id AS vehiculo_id, v.marca,
    v.modelo, v.placa, COUNT(c.id) AS total_citas
FROM  vehiculos v
INNER JOIN citas_servicio c ON c.vehiculo_id = v.id
GROUP BY v.id, v.marca, v.modelo, v.placa
HAVING COUNT(c.id) > 1
ORDER BY total_citas DESC;

-- ---------------------------------------------------------
-- 5) Servicios mas solicitados y promedio de precio final
-- ---------------------------------------------------------
SELECT
    s.nombre AS servicio, s.categoria,
    COUNT(c.id) AS veces_solicitado,
    ROUND(AVG(c.precio_final), 2) AS promedio_precio_final
FROM servicios s
INNER JOIN citas_servicio c ON c.servicio_id = s.id
GROUP BY s.id, s.nombre, s.categoria
ORDER BY veces_solicitado DESC;