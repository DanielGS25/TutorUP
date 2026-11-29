/* ============================================================
   TutorUP - 4.4.1 Consultas para la base de datos relacional
   3 por integrante (consultas, procedimientos almacenados y funciones).
   Ejecutar después de 01 y 02. Los ejemplos que modifican datos se
   ejecutan dentro de una transacción que se deshace (ROLLBACK).
   ============================================================ */
USE TutorUP;
GO
SET NOCOUNT ON;
GO

/* ************************************************************
   HIGUCHI ALVAREZ, VICTOR AKIO
   ************************************************************ */

/* V1. Función fn_PromedioTutor (HU03)
   Calificación promedio que los alumnos dan a un tutor. Solo cuenta
   reseñas visibles (las ocultadas por un administrador no influyen). */
CREATE OR ALTER FUNCTION dbo.fn_PromedioTutor (@id_tutor INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    RETURN (
        SELECT CAST(AVG(CAST(c.puntuacion AS DECIMAL(4,2))) AS DECIMAL(3,2))
        FROM Calificacion c
        JOIN Reserva r     ON r.id_reserva = c.id_reserva
        JOIN Sesion s      ON s.id_sesion = r.id_sesion
        JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
        WHERE tc.id_tutor = @id_tutor
          AND c.autor = 'Alumno'
          AND c.visible = 1
    );
END;
GO
-- Ejemplo
SELECT dbo.fn_PromedioTutor(2) AS promedio_natalia_vilchez;
GO

/* V2. Búsqueda de tutores por curso y día (HU02, HU03)
   Tutores aprobados con oferta activa del curso y disponibilidad ese día,
   con precio, modalidad y calificación promedio. */
DECLARE @curso VARCHAR(100) = 'Cálculo Diferencial',
        @dia   TINYINT      = 1;          -- 1 = lunes ... 7 = domingo
SELECT t.nombres + ' ' + t.apellidos          AS tutor,
       c.nombre                               AS curso,
       tc.precio_hora,
       tc.modalidad,
       CONVERT(CHAR(5), d.hora_inicio, 108)   AS desde,
       CONVERT(CHAR(5), d.hora_fin, 108)      AS hasta,
       ISNULL(CONVERT(VARCHAR(4), dbo.fn_PromedioTutor(t.id_tutor)), 'Sin reseñas') AS calificacion
FROM TutorCurso tc
JOIN Tutor t          ON t.id_tutor = tc.id_tutor
JOIN Curso c          ON c.id_curso = tc.id_curso
JOIN Disponibilidad d ON d.id_tutor = t.id_tutor
WHERE t.estado_validacion = 'Aprobado'
  AND tc.activo = 1
  AND c.nombre = @curso
  AND d.dia_semana = @dia
ORDER BY tc.precio_hora, calificacion DESC;
GO

/* V3. Ranking de tutores (HU03, HU19)
   Posición de cada tutor aprobado según su calificación promedio y su
   cantidad de tutorías completadas. */
WITH resumen AS (
    SELECT t.id_tutor,
           t.nombres + ' ' + t.apellidos AS tutor,
           t.tipo_tutor,
           COUNT(DISTINCT CASE WHEN s.estado = 'Completada' THEN s.id_sesion END) AS sesiones_dictadas,
           COUNT(DISTINCT CASE WHEN r.estado = 'Completada' THEN r.id_reserva END) AS alumnos_atendidos
    FROM Tutor t
    LEFT JOIN TutorCurso tc ON tc.id_tutor = t.id_tutor
    LEFT JOIN Sesion s      ON s.id_tutor_curso = tc.id_tutor_curso
    LEFT JOIN Reserva r     ON r.id_sesion = s.id_sesion
    WHERE t.estado_validacion = 'Aprobado'
    GROUP BY t.id_tutor, t.nombres, t.apellidos, t.tipo_tutor
)
SELECT RANK() OVER (ORDER BY dbo.fn_PromedioTutor(id_tutor) DESC, alumnos_atendidos DESC) AS puesto,
       tutor, tipo_tutor,
       dbo.fn_PromedioTutor(id_tutor) AS calificacion,
       sesiones_dictadas, alumnos_atendidos
FROM resumen
ORDER BY puesto;
GO

/* ************************************************************
   CARRILLO RISCO, KEVIN JOEL
   ************************************************************ */

/* K1. Procedimiento sp_ReservarSesion (HU04)
   Registra la reserva de un alumno validando lo que una restricción
   CHECK no puede revisar: estado de la sesión, cupo disponible, reserva
   duplicada y cruce de horario con otra tutoría del alumno. */
CREATE OR ALTER PROCEDURE dbo.sp_ReservarSesion
    @id_sesion INT,
    @id_alumno INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @estado VARCHAR(12), @cupo TINYINT, @fecha DATE, @inicio TIME(0), @fin TIME(0);

    BEGIN TRY
        BEGIN TRANSACTION;
        -- Bloquea la sesión para que dos alumnos no tomen el último cupo a la vez
        SELECT @estado = estado, @cupo = cupo_maximo, @fecha = fecha, @inicio = hora_inicio, @fin = hora_fin
        FROM Sesion WITH (UPDLOCK, HOLDLOCK)
        WHERE id_sesion = @id_sesion;

        IF @estado IS NULL
            THROW 50001, 'La sesión no existe.', 1;
        IF @estado <> 'Programada'
            THROW 50002, 'Solo se puede reservar una sesión programada.', 1;
        IF NOT EXISTS (SELECT 1 FROM Alumno WHERE id_alumno = @id_alumno AND estado = 'Activo')
            THROW 50003, 'El alumno no existe o está inactivo.', 1;
        IF EXISTS (SELECT 1 FROM Reserva WHERE id_sesion = @id_sesion AND id_alumno = @id_alumno)
            THROW 50004, 'El alumno ya tiene una reserva en esta sesión.', 1;
        IF (SELECT COUNT(*) FROM Reserva WHERE id_sesion = @id_sesion AND estado <> 'Cancelada') >= @cupo
            THROW 50005, 'La sesión no tiene cupos disponibles.', 1;
        IF EXISTS (SELECT 1
                   FROM Reserva r JOIN Sesion s ON s.id_sesion = r.id_sesion
                   WHERE r.id_alumno = @id_alumno AND r.estado IN ('Pendiente', 'Confirmada')
                     AND s.fecha = @fecha AND s.hora_inicio < @fin AND @inicio < s.hora_fin)
            THROW 50006, 'El alumno tiene otra tutoría en ese horario.', 1;

        INSERT INTO Reserva (id_sesion, id_alumno, estado) VALUES (@id_sesion, @id_alumno, 'Pendiente');
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;   -- deja la base como estaba
        THROW;                                     -- y devuelve el error original
    END CATCH;

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS id_reserva_nueva, 'Reserva registrada; pendiente de pago.' AS mensaje;
END;
GO
-- Ejemplo 1: reserva válida (se deshace al final)
BEGIN TRANSACTION;
    EXEC dbo.sp_ReservarSesion @id_sesion = 17, @id_alumno = 2;
ROLLBACK TRANSACTION;
-- Ejemplo 2: intentos que el procedimiento rechaza
BEGIN TRY EXEC dbo.sp_ReservarSesion @id_sesion = 15, @id_alumno = 2; END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje; END CATCH;
BEGIN TRY EXEC dbo.sp_ReservarSesion @id_sesion = 1, @id_alumno = 3; END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje; END CATCH;
GO

/* K2. Sesiones programadas con cupos disponibles (HU04, HU14)
   Lo que ve un alumno al buscar dónde reservar. */
SELECT s.id_sesion,
       c.nombre                                   AS curso,
       t.nombres + ' ' + t.apellidos              AS tutor,
       s.fecha,
       CONVERT(CHAR(5), s.hora_inicio, 108)       AS hora,
       s.modalidad,
       s.cupo_maximo,
       COUNT(r.id_reserva)                        AS ocupados,
       s.cupo_maximo - COUNT(r.id_reserva)        AS cupos_libres,
       CAST(tc.precio_hora * DATEDIFF(MINUTE, s.hora_inicio, s.hora_fin) / 60.0 AS DECIMAL(8,2)) AS precio_sesion
FROM Sesion s
JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
JOIN Tutor t       ON t.id_tutor = tc.id_tutor
JOIN Curso c       ON c.id_curso = tc.id_curso
LEFT JOIN Reserva r ON r.id_sesion = s.id_sesion AND r.estado <> 'Cancelada'
WHERE s.estado = 'Programada'
  AND s.fecha >= CAST(GETDATE() AS DATE)
GROUP BY s.id_sesion, c.nombre, t.nombres, t.apellidos, s.fecha, s.hora_inicio, s.hora_fin,
         s.modalidad, s.cupo_maximo, tc.precio_hora
HAVING s.cupo_maximo - COUNT(r.id_reserva) > 0
ORDER BY s.fecha, s.hora_inicio;
GO

/* K3. Reservas pendientes de pago (HU05)
   Reservas que el alumno aún no paga, con el monto y los días que faltan. */
SELECT r.id_reserva,
       a.nombres + ' ' + a.apellidos              AS alumno,
       c.nombre                                   AS curso,
       s.fecha,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), s.fecha) AS dias_para_la_sesion,
       CAST(tc.precio_hora * DATEDIFF(MINUTE, s.hora_inicio, s.hora_fin) / 60.0 AS DECIMAL(8,2)) AS monto_a_pagar,
       ISNULL(p.estado, 'Sin iniciar')            AS estado_pago,
       mp.nombre                                  AS metodo_elegido
FROM Reserva r
JOIN Alumno a      ON a.id_alumno = r.id_alumno
JOIN Sesion s      ON s.id_sesion = r.id_sesion
JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
JOIN Curso c       ON c.id_curso = tc.id_curso
LEFT JOIN Pago p        ON p.id_reserva = r.id_reserva
LEFT JOIN MetodoPago mp ON mp.id_metodo_pago = p.id_metodo_pago
WHERE r.estado = 'Pendiente'
  AND (p.id_pago IS NULL OR p.estado = 'Pendiente')
ORDER BY s.fecha;
GO

/* ************************************************************
   RAMÍREZ HUARCA, MIRELLA BRIGITTE
   ************************************************************ */

/* M1. Función fn_HorasAnticipacion (HU06)
   Horas entre la cancelación de una reserva y el inicio de su sesión.
   Devuelve NULL si la reserva no está cancelada. Reemplaza a la antigua
   columna horas_anticipacion, que era un dato derivado. */
CREATE OR ALTER FUNCTION dbo.fn_HorasAnticipacion (@id_reserva INT)
RETURNS DECIMAL(8,1)
AS
BEGIN
    RETURN (
        SELECT CAST(DATEDIFF(MINUTE, r.fecha_cancelacion,
                             DATEADD(MINUTE, DATEDIFF(MINUTE, CAST('00:00' AS TIME(0)), s.hora_inicio),
                                     CAST(s.fecha AS DATETIME2(0)))) / 60.0 AS DECIMAL(8,1))
        FROM Reserva r
        JOIN Sesion s ON s.id_sesion = r.id_sesion
        WHERE r.id_reserva = @id_reserva
          AND r.estado = 'Cancelada'
    );
END;
GO
-- Ejemplo: anticipación con la que se cancelaron las reservas
SELECT r.id_reserva, r.cancelado_por, r.fecha_cancelacion,
       dbo.fn_HorasAnticipacion(r.id_reserva) AS horas_anticipacion,
       r.monto_reembolso
FROM Reserva r
WHERE r.estado = 'Cancelada'
ORDER BY r.id_reserva;
GO

/* M2. Procedimiento sp_CancelarReserva (HU06)
   Cancela una reserva y aplica la política de reembolso: se devuelve todo
   si cancela el tutor o si el alumno avisa con 24 horas o más. */
CREATE OR ALTER PROCEDURE dbo.sp_CancelarReserva
    @id_reserva    INT,
    @cancelado_por VARCHAR(6),
    @motivo        VARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @estado VARCHAR(12), @inicio DATETIME2(0), @horas DECIMAL(8,1),
            @pagado DECIMAL(8,2), @reembolso DECIMAL(8,2), @ahora DATETIME2(0) = SYSDATETIME();

    IF @cancelado_por NOT IN ('Alumno', 'Tutor')
        THROW 50011, 'cancelado_por debe ser Alumno o Tutor.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @estado = r.estado,
               @inicio = DATEADD(MINUTE, DATEDIFF(MINUTE, CAST('00:00' AS TIME(0)), s.hora_inicio), CAST(s.fecha AS DATETIME2(0)))
        FROM Reserva r WITH (UPDLOCK)
        JOIN Sesion s ON s.id_sesion = r.id_sesion
        WHERE r.id_reserva = @id_reserva;

        IF @estado IS NULL
            THROW 50012, 'La reserva no existe.', 1;
        IF @estado NOT IN ('Pendiente', 'Confirmada')
            THROW 50013, 'Solo se puede cancelar una reserva pendiente o confirmada.', 1;
        IF @inicio <= @ahora
            THROW 50014, 'La sesión ya empezó; no se puede cancelar.', 1;

        SET @horas  = DATEDIFF(MINUTE, @ahora, @inicio) / 60.0;
        SET @pagado = ISNULL((SELECT monto FROM Pago WHERE id_reserva = @id_reserva AND estado = 'Pagado'), 0);
        SET @reembolso = CASE WHEN @cancelado_por = 'Tutor' OR @horas >= 24 THEN @pagado ELSE 0 END;

        UPDATE Reserva
        SET estado = 'Cancelada', cancelado_por = @cancelado_por, motivo_cancelacion = @motivo,
            fecha_cancelacion = @ahora, monto_reembolso = @reembolso
        WHERE id_reserva = @id_reserva;

        IF @reembolso > 0
            UPDATE Pago SET estado = 'Reembolsado' WHERE id_reserva = @id_reserva;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;   -- deja la base como estaba
        THROW;                                     -- y devuelve el error original
    END CATCH;
    SELECT @id_reserva AS id_reserva, @horas AS horas_de_anticipacion, @pagado AS monto_pagado, @reembolso AS reembolso;
END;
GO
-- Ejemplo: el alumno 3 cancela su reserva confirmada del 03/12 (se deshace al final)
BEGIN TRANSACTION;
    DECLARE @r INT = (SELECT id_reserva FROM Reserva WHERE id_sesion = 17 AND id_alumno = 3);
    EXEC dbo.sp_CancelarReserva @id_reserva = @r, @cancelado_por = 'Alumno', @motivo = 'Se cruzó con un examen.';
    SELECT r.estado, r.monto_reembolso, p.estado AS estado_pago
    FROM Reserva r LEFT JOIN Pago p ON p.id_reserva = r.id_reserva WHERE r.id_reserva = @r;
ROLLBACK TRANSACTION;
GO

/* M3. Reporte de cancelaciones por curso (HU19)
   Cuántas reservas se cancelan, quién cancela, anticipación promedio y
   cuánto se devolvió. */
SELECT c.nombre                                                       AS curso,
       COUNT(*)                                                       AS reservas,
       SUM(CASE WHEN r.estado = 'Cancelada' THEN 1 ELSE 0 END)        AS canceladas,
       CAST(100.0 * SUM(CASE WHEN r.estado = 'Cancelada' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS porcentaje,
       SUM(CASE WHEN r.cancelado_por = 'Alumno' THEN 1 ELSE 0 END)    AS por_alumno,
       SUM(CASE WHEN r.cancelado_por = 'Tutor' THEN 1 ELSE 0 END)     AS por_tutor,
       CAST(AVG(dbo.fn_HorasAnticipacion(r.id_reserva)) AS DECIMAL(8,1)) AS anticipacion_promedio_h,
       ISNULL(SUM(r.monto_reembolso), 0)                              AS total_reembolsado
FROM Reserva r
JOIN Sesion s      ON s.id_sesion = r.id_sesion
JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
JOIN Curso c       ON c.id_curso = tc.id_curso
GROUP BY c.nombre
HAVING SUM(CASE WHEN r.estado = 'Cancelada' THEN 1 ELSE 0 END) > 0
ORDER BY porcentaje DESC;
GO

/* ************************************************************
   QUINTO PORROA, KAIKE FELIX AUGUSTO
   ************************************************************ */

/* Q1. Función de tabla fn_IngresosTutor (HU15)
   Ingresos de un tutor por mes: monto cobrado, comisión de TutorUP y
   neto. Solo cuenta pagos efectivos (no pendientes ni reembolsados). */
CREATE OR ALTER FUNCTION dbo.fn_IngresosTutor (@id_tutor INT)
RETURNS TABLE
AS
RETURN (
    SELECT YEAR(s.fecha)                 AS anio,
           MONTH(s.fecha)                AS mes,
           COUNT(*)                      AS pagos,
           SUM(p.monto)                  AS bruto,
           SUM(p.comision)               AS comision_tutorup,
           SUM(p.monto - p.comision)     AS neto
    FROM Pago p
    JOIN Reserva r     ON r.id_reserva = p.id_reserva
    JOIN Sesion s      ON s.id_sesion = r.id_sesion
    JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
    WHERE tc.id_tutor = @id_tutor
      AND p.estado = 'Pagado'
    GROUP BY YEAR(s.fecha), MONTH(s.fecha)
);
GO
-- Ejemplo 1: ingresos de Ricardo Palacios (tutor 1)
SELECT * FROM dbo.fn_IngresosTutor(1) ORDER BY anio, mes;
-- Ejemplo 2: neto acumulado de todos los tutores aprobados
SELECT t.nombres + ' ' + t.apellidos AS tutor, SUM(i.neto) AS neto_total
FROM Tutor t
CROSS APPLY dbo.fn_IngresosTutor(t.id_tutor) i
GROUP BY t.nombres, t.apellidos
ORDER BY neto_total DESC;
GO

/* Q2. Historial de tutorías y gasto de un alumno (HU10)
   Cada reserva del alumno con su estado, lo pagado y lo devuelto, y el
   gasto acumulado. */
DECLARE @id_alumno INT = 1;
SELECT s.fecha,
       c.nombre                                   AS curso,
       t.nombres + ' ' + t.apellidos              AS tutor,
       r.estado                                   AS estado_reserva,
       ISNULL(p.monto, 0)                         AS pagado,
       ISNULL(r.monto_reembolso, 0)               AS reembolsado,
       SUM(CASE WHEN p.estado IN ('Pagado', 'Reembolsado') THEN p.monto ELSE 0 END - ISNULL(r.monto_reembolso, 0))
           OVER (ORDER BY s.fecha, r.id_reserva)  AS gasto_acumulado
FROM Reserva r
JOIN Sesion s      ON s.id_sesion = r.id_sesion
JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
JOIN Tutor t       ON t.id_tutor = tc.id_tutor
JOIN Curso c       ON c.id_curso = tc.id_curso
LEFT JOIN Pago p   ON p.id_reserva = r.id_reserva
WHERE r.id_alumno = @id_alumno
ORDER BY s.fecha, r.id_reserva;
GO

/* Q3. Material disponible para un alumno (HU08)
   Archivos de las sesiones en las que el alumno tiene una reserva activa. */
DECLARE @id_alumno INT = 13;
SELECT c.nombre        AS curso,
       s.fecha         AS sesion,
       m.titulo,
       m.tipo,
       m.url
FROM Reserva r
JOIN Sesion s      ON s.id_sesion = r.id_sesion
JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
JOIN Curso c       ON c.id_curso = tc.id_curso
JOIN Material m    ON m.id_sesion = s.id_sesion
WHERE r.id_alumno = @id_alumno
  AND r.estado <> 'Cancelada'
ORDER BY s.fecha, m.titulo;
GO

/* ************************************************************
   GARCIA SANCHEZ, DANIEL MIGUEL
   ************************************************************ */

/* D1. Procedimiento sp_ValidarTutor (HU17)
   Un administrador aprueba o rechaza la postulación de un tutor. Si lo
   rechaza, sus ofertas de cursos quedan inactivas. */
CREATE OR ALTER PROCEDURE dbo.sp_ValidarTutor
    @id_tutor         INT,
    @id_administrador INT,
    @decision         VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @decision NOT IN ('Aprobado', 'Rechazado')
        THROW 50021, 'La decisión debe ser Aprobado o Rechazado.', 1;
    IF NOT EXISTS (SELECT 1 FROM Administrador WHERE id_administrador = @id_administrador)
        THROW 50022, 'El administrador no existe.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM Tutor WITH (UPDLOCK) WHERE id_tutor = @id_tutor AND estado_validacion = 'Pendiente')
            THROW 50023, 'El tutor no existe o ya fue validado.', 1;

        UPDATE Tutor
        SET estado_validacion = @decision,
            fecha_validacion  = CAST(GETDATE() AS DATE),
            id_administrador  = @id_administrador
        WHERE id_tutor = @id_tutor;

        IF @decision = 'Rechazado'
            UPDATE TutorCurso SET activo = 0 WHERE id_tutor = @id_tutor;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;   -- deja la base como estaba
        THROW;                                     -- y devuelve el error original
    END CATCH;
    SELECT id_tutor, nombres + ' ' + apellidos AS tutor, estado_validacion, fecha_validacion, id_administrador
    FROM Tutor WHERE id_tutor = @id_tutor;
END;
GO
-- Ejemplo: la administradora 1 aprueba al tutor pendiente (se deshace al final)
BEGIN TRANSACTION;
    EXEC dbo.sp_ValidarTutor @id_tutor = 7, @id_administrador = 1, @decision = 'Aprobado';
ROLLBACK TRANSACTION;
BEGIN TRY EXEC dbo.sp_ValidarTutor @id_tutor = 1, @id_administrador = 1, @decision = 'Rechazado'; END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje; END CATCH;
GO

/* D2. Postulaciones de tutores por revisar (HU17)
   Tutores pendientes con los días que llevan esperando y los resultados
   de las validaciones ya resueltas por cada administrador. */
SELECT t.nombres + ' ' + t.apellidos                  AS tutor,
       t.tipo_tutor,
       t.fecha_registro                               AS postulo_el,
       DATEDIFF(DAY, t.fecha_registro, GETDATE())     AS dias_esperando,
       t.descripcion
FROM Tutor t
WHERE t.estado_validacion = 'Pendiente'
ORDER BY dias_esperando DESC;

SELECT a.nombres + ' ' + a.apellidos                  AS administrador,
       SUM(CASE WHEN t.estado_validacion = 'Aprobado' THEN 1 ELSE 0 END)  AS aprobados,
       SUM(CASE WHEN t.estado_validacion = 'Rechazado' THEN 1 ELSE 0 END) AS rechazados,
       AVG(DATEDIFF(DAY, t.fecha_registro, t.fecha_validacion))         AS dias_promedio_de_respuesta
FROM Administrador a
JOIN Tutor t ON t.id_administrador = a.id_administrador
GROUP BY a.nombres, a.apellidos;
GO

/* D3. Cursos más demandados e ingresos de la plataforma (HU19)
   Reservas efectivas, alumnos distintos, ingresos cobrados y comisión de
   TutorUP por curso, con su posición en el ranking. */
SELECT DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT r.id_reserva) DESC) AS puesto,
       c.nombre                                          AS curso,
       u.siglas                                          AS universidad,
       COUNT(DISTINCT r.id_reserva)                      AS reservas,
       COUNT(DISTINCT r.id_alumno)                       AS alumnos,
       ISNULL(SUM(CASE WHEN p.estado = 'Pagado' THEN p.monto END), 0)    AS ingresos,
       ISNULL(SUM(CASE WHEN p.estado = 'Pagado' THEN p.comision END), 0) AS comision_tutorup
FROM Curso c
JOIN Carrera ca    ON ca.id_carrera = c.id_carrera
JOIN Universidad u ON u.id_universidad = ca.id_universidad
JOIN TutorCurso tc ON tc.id_curso = c.id_curso
JOIN Sesion s      ON s.id_tutor_curso = tc.id_tutor_curso
JOIN Reserva r     ON r.id_sesion = s.id_sesion AND r.estado <> 'Cancelada'
LEFT JOIN Pago p   ON p.id_reserva = r.id_reserva
GROUP BY c.nombre, u.siglas
ORDER BY puesto, ingresos DESC;
GO
