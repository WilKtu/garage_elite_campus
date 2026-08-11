-- =========================================================
-- Garage Elite Campus
-- Procedimientos almacenados: CRUD de citas_servicio
-- =========================================================

USE campuslands_mysql;

-- =========================================================
-- 1) CREATE: sp_crear_cita_servicio
--    Crea una cita en estado 'pendiente'.
--    Valida existencia de vehiculo, servicio y mecanico,
--    que el mecanico este activo, precio >= 0 y fecha no nula.
-- =========================================================
DROP PROCEDURE IF EXISTS sp_crear_cita_servicio;

DELIMITER //
CREATE PROCEDURE sp_crear_cita_servicio(
    IN  p_vehiculo_id      INT,
    IN  p_servicio_id      INT,
    IN  p_mecanico_id      INT,
    IN  p_fecha_programada DATETIME,
    IN  p_precio_final     DECIMAL(10,2),
    IN  p_notas            VARCHAR(255),
    OUT p_cita_id          INT
)
sp_body: BEGIN
    DECLARE v_existe_vehiculo INT DEFAULT 0;
    DECLARE v_existe_servicio INT DEFAULT 0;
    DECLARE v_mecanico_activo INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validacion: fecha no nula
    IF p_fecha_programada IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha programada no puede ser nula';
    END IF;

    -- Validacion: precio no negativo
    IF p_precio_final < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El precio final no puede ser negativo';
    END IF;

    -- Validacion: el vehiculo debe existir
    SELECT COUNT(*) INTO v_existe_vehiculo FROM vehiculos WHERE id = p_vehiculo_id;
    IF v_existe_vehiculo = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El vehiculo indicado no existe';
    END IF;

    -- Validacion: el servicio debe existir
    SELECT COUNT(*) INTO v_existe_servicio FROM servicios WHERE id = p_servicio_id;
    IF v_existe_servicio = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El servicio indicado no existe';
    END IF;

    -- Validacion: el mecanico debe existir y estar activo
    SELECT COUNT(*) INTO v_mecanico_activo
        FROM mecanicos WHERE id = p_mecanico_id AND activo = 1;
    IF v_mecanico_activo = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El mecanico no existe o no esta activo';
    END IF;

    START TRANSACTION;

    INSERT INTO citas_servicio (
        vehiculo_id, servicio_id, mecanico_id, fecha_programada,
        estado, precio_final, notas
    ) VALUES (
        p_vehiculo_id, p_servicio_id, p_mecanico_id, p_fecha_programada,
        'pendiente', p_precio_final, p_notas
    );

    SET p_cita_id = LAST_INSERT_ID();

    COMMIT;
END sp_body //
DELIMITER ;


-- =========================================================
-- 2) READ: sp_listar_citas_servicio
--    Filtra por estado. Si p_estado es NULL, lista todas.
-- =========================================================
DROP PROCEDURE IF EXISTS sp_listar_citas_servicio;

DELIMITER //
CREATE PROCEDURE sp_listar_citas_servicio(
    IN p_estado VARCHAR(20)
)
BEGIN
    -- Validacion: si se indica estado, debe ser uno de los permitidos
    IF p_estado IS NOT NULL
       AND p_estado NOT IN ('pendiente', 'en_proceso', 'completada', 'cancelada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El estado indicado no es valido';
    END IF;

    SELECT
        c.id                AS cita_id,
        cli.nombre          AS cliente,
        v.marca             AS vehiculo_marca,
        v.modelo            AS vehiculo_modelo,
        v.placa             AS vehiculo_placa,
        s.nombre            AS servicio,
        m.nombre            AS mecanico,
        c.fecha_programada  AS fecha_programada,
        c.estado            AS estado,
        c.precio_final      AS precio_final,
        c.notas             AS notas
    FROM citas_servicio c
    INNER JOIN vehiculos v  ON v.id  = c.vehiculo_id
    INNER JOIN clientes cli ON cli.id = v.cliente_id
    INNER JOIN servicios s  ON s.id  = c.servicio_id
    INNER JOIN mecanicos m  ON m.id  = c.mecanico_id
    WHERE (p_estado IS NULL OR c.estado = p_estado)
    ORDER BY c.fecha_programada ASC;
END //
DELIMITER ;


-- =========================================================
-- 3) UPDATE: sp_actualizar_cita_servicio
--    Permite cambiar mecanico, fecha, estado, precio y notas.
--    No permite actualizar una cita cancelada.
-- =========================================================
DROP PROCEDURE IF EXISTS sp_actualizar_cita_servicio;

DELIMITER //
CREATE PROCEDURE sp_actualizar_cita_servicio(
    IN p_cita_id            INT,
    IN p_mecanico_id        INT,
    IN p_fecha_programada   DATETIME,
    IN p_estado             VARCHAR(20),
    IN p_precio_final       DECIMAL(10,2),
    IN p_notas              VARCHAR(255)
)
sp_body: BEGIN
    DECLARE v_estado_actual VARCHAR(20);
    DECLARE v_mecanico_activo INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validacion: la cita debe existir
    SELECT estado INTO v_estado_actual
        FROM citas_servicio WHERE id = p_cita_id;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita indicada no existe';
    END IF;

    -- Validacion: no se puede actualizar una cita cancelada
    IF v_estado_actual = 'cancelada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede actualizar una cita cancelada';
    END IF;

    -- Validacion: estado permitido
    IF p_estado NOT IN ('pendiente', 'en_proceso', 'completada', 'cancelada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El estado indicado no es valido';
    END IF;

    -- Validacion: fecha no nula
    IF p_fecha_programada IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha programada no puede ser nula';
    END IF;

    -- Validacion: precio no negativo
    IF p_precio_final < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El precio final no puede ser negativo';
    END IF;

    -- Validacion: mecanico debe existir y estar activo
    SELECT COUNT(*) INTO v_mecanico_activo
        FROM mecanicos WHERE id = p_mecanico_id AND activo = 1;
    IF v_mecanico_activo = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El mecanico no existe o no esta activo';
    END IF;

    START TRANSACTION;

    UPDATE citas_servicio
    SET mecanico_id      = p_mecanico_id,
        fecha_programada = p_fecha_programada,
        estado           = p_estado,
        precio_final     = p_precio_final,
        notas            = p_notas,
        actualizado_en   = NOW()
    WHERE id = p_cita_id;

    COMMIT;
END sp_body //
DELIMITER ;


-- =========================================================
-- 4) CANCEL (delete logico): sp_cancelar_cita_servicio
--    Cambia el estado a 'cancelada' y agrega motivo en notas.
--    Nunca borra el registro fisicamente.
-- =========================================================
DROP PROCEDURE IF EXISTS sp_cancelar_cita_servicio;

DELIMITER //
CREATE PROCEDURE sp_cancelar_cita_servicio(
    IN p_cita_id INT,
    IN p_motivo  VARCHAR(255)
)
sp_body: BEGIN
    DECLARE v_estado_actual VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT estado INTO v_estado_actual
        FROM citas_servicio WHERE id = p_cita_id;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita indicada no existe';
    END IF;

    IF v_estado_actual = 'cancelada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita ya se encuentra cancelada';
    END IF;

    START TRANSACTION;

    UPDATE citas_servicio
    SET estado         = 'cancelada',
        notas          = CONCAT('Cancelada: ', p_motivo),
        actualizado_en = NOW()
    WHERE id = p_cita_id;

    COMMIT;
END sp_body //
DELIMITER ;


-- =========================================================
-- 5) DELETE controlado (opcional): sp_eliminar_cita_borrador
--    Solo elimina citas en estado 'pendiente' (sin trabajo iniciado).
--    No se permite borrar citas completadas, en_proceso o canceladas
--    porque forman parte del historial de servicio del taller y
--    de la trazabilidad de pagos/mecanicos.
-- =========================================================
DROP PROCEDURE IF EXISTS sp_eliminar_cita_borrador;

DELIMITER //
CREATE PROCEDURE sp_eliminar_cita_borrador(
    IN p_cita_id INT
)
sp_body: BEGIN
    DECLARE v_estado_actual VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT estado INTO v_estado_actual
        FROM citas_servicio WHERE id = p_cita_id;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita indicada no existe';
    END IF;

    IF v_estado_actual <> 'pendiente' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Solo se pueden eliminar citas en estado pendiente (borrador)';
    END IF;

    START TRANSACTION;
    DELETE FROM citas_servicio WHERE id = p_cita_id;
    COMMIT;
END sp_body //
DELIMITER ;