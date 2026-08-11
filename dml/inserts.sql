-- =========================================================
-- Garage Elite Campus
-- DML: datos de prueba
-- =========================================================

USE campuslands_mysql;

-- ---------------------------------------------------------
-- Clientes (5)
-- ---------------------------------------------------------
INSERT INTO clientes (nombre, telefono, email, estado) VALUES
('Laura Gomez',     '3001112233', 'laura.gomez@correo.com',     'activo'),
('Andres Cifuentes', '3012223344', 'andres.cifuentes@correo.com', 'activo'),
('Camila Rojas',    '3023334455', 'camila.rojas@correo.com',    'activo'),
('Julian Torres',   '3034445566', 'julian.torres@correo.com',   'activo'),
('Mariana Suarez',  '3045556677', 'mariana.suarez@correo.com',  'activo');

-- ---------------------------------------------------------
-- Vehiculos (7)
-- ---------------------------------------------------------
INSERT INTO vehiculos (cliente_id, tipo, marca, modelo, placa, anio) VALUES
(1, 'moto',           'Ducati',     'Panigale V4',   'MOT-101', 2023),
(1, 'auto_lujo',      'BMW',        'M4 Competition', 'LUX-201', 2022),
(2, 'hiperdeportivo', 'Lamborghini','Huracan STO',   'HYP-301', 2023),
(3, 'moto',           'Kawasaki',   'Ninja ZX-10R',  'MOT-102', 2021),
(3, 'auto_lujo',      'Mercedes',   'AMG GT',        'LUX-202', 2020),
(4, 'hiperdeportivo', 'Ferrari',    '488 Pista',     'HYP-302', 2022),
(5, 'moto',           'Yamaha',     'R1M',           'MOT-103', 2024);

-- ---------------------------------------------------------
-- Mecanicos (4)
-- ---------------------------------------------------------
INSERT INTO mecanicos (nombre, especialidad, activo) VALUES
('Carlos Mendez',   'motos_alto_cilindraje', 1),
('Diana Herrera',   'autos_de_lujo',         1),
('Felipe Ramirez',  'motores_hiperdeportivos', 1),
('Santiago Peña',   'electronica_vehicular', 0);  -- inactivo a proposito para probar validacion

-- ---------------------------------------------------------
-- Servicios (5)
-- ---------------------------------------------------------
INSERT INTO servicios (nombre, categoria, precio_base, duracion_min) VALUES
('Cambio de aceite y filtros',      'mantenimiento', 250.00, 60),
('Ajuste y calibracion de motor',   'mecanica',       850.00, 180),
('Revision pre-carrera',            'pista',          600.00, 120),
('Cambio de pastillas de freno',    'mantenimiento',  300.00, 90),
('Diagnostico electronico completo','diagnostico',    400.00, 75);

-- ---------------------------------------------------------
-- Citas de servicio (10)
-- ---------------------------------------------------------
INSERT INTO citas_servicio (vehiculo_id, servicio_id, mecanico_id, fecha_programada, estado, precio_final, notas) VALUES
(1, 3, 1, '2026-08-10 09:00:00', 'pendiente',   600.00, 'Cliente pide revision antes de carrera de fin de semana'),
(2, 2, 2, '2026-08-11 10:00:00', 'pendiente',   900.00, 'Ajuste de motor tras track day'),
(3, 3, 3, '2026-08-09 08:30:00', 'en_proceso',  650.00, 'Revision de suspension incluida'),
(4, 1, 1, '2026-08-08 14:00:00', 'completada',  250.00, 'Mantenimiento de rutina'),
(5, 4, 2, '2026-08-07 16:00:00', 'completada',  320.00, 'Cambio de pastillas delanteras y traseras'),
(6, 2, 3, '2026-08-12 11:00:00', 'pendiente',   950.00, 'Cliente autorizo repuestos originales'),
(7, 1, 1, '2026-08-13 09:30:00', 'pendiente',   250.00, 'Primer mantenimiento de la moto'),
(1, 5, 3, '2026-08-06 15:00:00', 'cancelada',   400.00, 'Cliente cancelo por cambio de agenda'),
(3, 4, 1, '2026-08-14 10:00:00', 'pendiente',   300.00, 'Revisar desgaste de disco delantero'),
(2, 5, 2, '2026-08-05 13:00:00', 'completada',  400.00, 'Diagnostico previo a venta del vehiculo');