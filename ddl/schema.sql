-- =========================================================
-- Garage Elite Campus
-- DDL: base de datos, tablas, llaves y restricciones
-- =========================================================

DROP DATABASE IF EXISTS campuslands_mysql;
CREATE DATABASE campuslands_mysql
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE campuslands_mysql;

-- ---------------------------------------------------------
-- Tabla: clientes
-- ---------------------------------------------------------
CREATE TABLE clientes (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    telefono    VARCHAR(20)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    estado      VARCHAR(20)  NOT NULL DEFAULT 'activo',
    creado_en   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_clientes_estado CHECK (estado IN ('activo', 'inactivo'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------
-- Tabla: vehiculos
-- ---------------------------------------------------------
CREATE TABLE vehiculos (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id  INT NOT NULL,
    tipo        VARCHAR(30)  NOT NULL,
    marca       VARCHAR(50)  NOT NULL,
    modelo      VARCHAR(50)  NOT NULL,
    placa       VARCHAR(15)  NOT NULL UNIQUE,
    anio        INT          NOT NULL,
    CONSTRAINT fk_vehiculos_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_vehiculos_tipo CHECK (tipo IN ('moto', 'auto_lujo', 'hiperdeportivo')),
    CONSTRAINT chk_vehiculos_anio CHECK (anio BETWEEN 1950 AND 2100)
) ENGINE = InnoDB;

-- ---------------------------------------------------------
-- Tabla: mecanicos
-- ---------------------------------------------------------
CREATE TABLE mecanicos (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    especialidad VARCHAR(50)  NOT NULL,
    activo       TINYINT(1)   NOT NULL DEFAULT 1
) ENGINE = InnoDB;

-- ---------------------------------------------------------
-- Tabla: servicios (catálogo)
-- ---------------------------------------------------------
CREATE TABLE servicios (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    nombre        VARCHAR(100)   NOT NULL,
    categoria     VARCHAR(50)    NOT NULL,
    precio_base   DECIMAL(10,2)  NOT NULL,
    duracion_min  INT            NOT NULL,
    CONSTRAINT chk_servicios_precio CHECK (precio_base >= 0),
    CONSTRAINT chk_servicios_duracion CHECK (duracion_min > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------
-- Tabla: citas_servicio (tabla transaccional)
-- ---------------------------------------------------------
CREATE TABLE citas_servicio (
    id                 INT AUTO_INCREMENT PRIMARY KEY,
    vehiculo_id        INT NOT NULL,
    servicio_id        INT NOT NULL,
    mecanico_id        INT NOT NULL,
    fecha_programada   DATETIME NOT NULL,
    estado             VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    precio_final       DECIMAL(10,2) NOT NULL,
    notas              VARCHAR(255) NULL,
    creado_en          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actualizado_en      DATETIME NULL,
    CONSTRAINT fk_cita_vehiculo
        FOREIGN KEY (vehiculo_id) REFERENCES vehiculos(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cita_servicio
        FOREIGN KEY (servicio_id) REFERENCES servicios(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cita_mecanico
        FOREIGN KEY (mecanico_id) REFERENCES mecanicos(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_cita_estado CHECK (estado IN ('pendiente', 'en_proceso', 'completada', 'cancelada')),
    CONSTRAINT chk_cita_precio CHECK (precio_final >= 0)
) ENGINE = InnoDB;

-- Índices de apoyo para los reportes (dql/consultas.sql)
CREATE INDEX idx_cita_estado ON citas_servicio (estado);
CREATE INDEX idx_cita_fecha  ON citas_servicio (fecha_programada);