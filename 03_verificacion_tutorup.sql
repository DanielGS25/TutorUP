/* ============================================================
   TutorUP - Verificación de la carga y de las restricciones
   Ejecutar después de 01 y 02. No deja cambios en los datos.
   ============================================================ */
USE TutorUP;
GO
SET NOCOUNT ON;

PRINT '1) Filas por tabla';
SELECT t.name AS tabla, SUM(p.rows) AS filas
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;

PRINT '2) Restricciones deshabilitadas o no confiables (debe salir vacío)';
SELECT name, OBJECT_NAME(parent_object_id) AS tabla FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1
UNION ALL
SELECT name, OBJECT_NAME(parent_object_id) FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1;

PRINT '3) Reglas del negocio (cada consulta debe salir vacía)';
-- 3a. Sesiones con más reservas activas que su cupo
SELECT s.id_sesion, s.cupo_maximo, COUNT(*) AS reservas_activas
FROM Sesion s JOIN Reserva r ON r.id_sesion = s.id_sesion AND r.estado <> 'Cancelada'
GROUP BY s.id_sesion, s.cupo_maximo
HAVING COUNT(*) > s.cupo_maximo;
-- 3b. Calificaciones de reservas que no se completaron
SELECT c.id_calificacion, r.estado
FROM Calificacion c JOIN Reserva r ON r.id_reserva = c.id_reserva
WHERE r.estado <> 'Completada';
-- 3c. Pagos reembolsados sin cancelación con reembolso
SELECT p.id_pago, r.estado, r.monto_reembolso
FROM Pago p JOIN Reserva r ON r.id_reserva = p.id_reserva
WHERE p.estado = 'Reembolsado' AND NOT (r.estado = 'Cancelada' AND r.monto_reembolso > 0);
-- 3d. Sesiones con una modalidad que el tutor no ofrece en ese curso
SELECT s.id_sesion, s.modalidad, tc.modalidad AS ofrecida
FROM Sesion s JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso
WHERE tc.modalidad <> 'Ambas' AND tc.modalidad <> s.modalidad;
-- 3e. Sesiones de tutores que no están aprobados
SELECT s.id_sesion, t.estado_validacion
FROM Sesion s JOIN TutorCurso tc ON tc.id_tutor_curso = s.id_tutor_curso JOIN Tutor t ON t.id_tutor = tc.id_tutor
WHERE t.estado_validacion <> 'Aprobado';

PRINT '4) Pruebas de restricciones: cada INSERT inválido debe ser rechazado';
DECLARE @pruebas TABLE (prueba VARCHAR(80), resultado VARCHAR(200));
BEGIN TRY INSERT INTO Alumno (id_carrera, nombres, apellidos, dni, correo, fecha_nacimiento, ciclo_actual)
           VALUES (1, 'Prueba', 'DNI', '1234ABCD', 'prueba.dni@test.pe', '2005-01-01', 1);
           INSERT INTO @pruebas VALUES ('DNI con letras', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('DNI con letras', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Alumno (id_carrera, nombres, apellidos, dni, correo, fecha_nacimiento, ciclo_actual)
           VALUES (1, 'Prueba', 'Duplicado', '71234561', 'otro.correo@test.pe', '2005-01-01', 1);
           INSERT INTO @pruebas VALUES ('DNI duplicado', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('DNI duplicado', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Sesion (id_tutor_curso, fecha, hora_inicio, hora_fin, modalidad, cupo_maximo)
           VALUES (1, '2026-12-10', '18:00', '20:00', 'Virtual', 2);
           INSERT INTO @pruebas VALUES ('Sesión virtual sin enlace', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Sesión virtual sin enlace', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Sesion (id_tutor_curso, fecha, hora_inicio, hora_fin, modalidad, cupo_maximo, enlace_virtual)
           VALUES (1, '2026-12-10', '20:00', '18:00', 'Virtual', 2, 'https://meet.tutorup.pe/s/x');
           INSERT INTO @pruebas VALUES ('Hora fin antes del inicio', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Hora fin antes del inicio', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Reserva (id_sesion, id_alumno, estado) VALUES (17, 2, 'Cancelada');
           INSERT INTO @pruebas VALUES ('Cancelada sin motivo', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Cancelada sin motivo', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Reserva (id_sesion, id_alumno) VALUES (1, 1);
           INSERT INTO @pruebas VALUES ('Misma reserva dos veces', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Misma reserva dos veces', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Pago (id_reserva, id_metodo_pago, monto, comision) VALUES (1, 1, 90, 13.5);
           INSERT INTO @pruebas VALUES ('Segundo pago de una reserva', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Segundo pago de una reserva', ERROR_MESSAGE()); END CATCH;

DECLARE @sin_pago INT = (SELECT TOP 1 r.id_reserva FROM Reserva r
                         WHERE NOT EXISTS (SELECT 1 FROM Pago p WHERE p.id_reserva = r.id_reserva));
BEGIN TRY INSERT INTO Pago (id_reserva, id_metodo_pago, monto, comision) VALUES (@sin_pago, 1, 50, 80);
           INSERT INTO @pruebas VALUES ('Comisión mayor al monto', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Comisión mayor al monto', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Calificacion (id_reserva, autor, puntuacion) VALUES (1, 'Tutor', 6);
           INSERT INTO @pruebas VALUES ('Puntuación 6', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Puntuación 6', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Tutor (nombres, apellidos, dni, correo, tipo_tutor, estado_validacion)
           VALUES ('Prueba', 'Validación', '70000001', 'prueba.val@test.pe', 'Profesional', 'Aprobado');
           INSERT INTO @pruebas VALUES ('Tutor aprobado sin administrador', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Tutor aprobado sin administrador', ERROR_MESSAGE()); END CATCH;

BEGIN TRY INSERT INTO Reserva (id_sesion, id_alumno) VALUES (999, 1);
           INSERT INTO @pruebas VALUES ('Reserva de una sesión inexistente', 'ACEPTADO (error)'); END TRY
BEGIN CATCH INSERT INTO @pruebas VALUES ('Reserva de una sesión inexistente', ERROR_MESSAGE()); END CATCH;

SELECT prueba, LEFT(resultado, 120) AS resultado FROM @pruebas;
GO
