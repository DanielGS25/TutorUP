/* ============================================================
   TutorUP - Script de carga de datos de prueba
   Ejecutar después de 01_creacion_tutorup.sql.
   Datos ficticios generados con generar_carga.py (no editar a mano).
   ============================================================ */
USE TutorUP;
GO
SET NOCOUNT ON;

-- Vaciar tablas (de hijas a padres) para poder volver a ejecutar la carga
DELETE FROM Material;
DELETE FROM Calificacion;
DELETE FROM Pago;
DELETE FROM Reserva;
DELETE FROM Sesion;
DELETE FROM Disponibilidad;
DELETE FROM TutorCurso;
DELETE FROM Tutor;
DELETE FROM Administrador;
DELETE FROM Alumno;
DELETE FROM Curso;
DELETE FROM Carrera;
DELETE FROM Universidad;
DELETE FROM MetodoPago;
GO

SET XACT_ABORT ON;   -- ante cualquier error se deshace toda la carga
BEGIN TRANSACTION;

-- Métodos de pago
SET IDENTITY_INSERT MetodoPago ON;
INSERT INTO MetodoPago (id_metodo_pago, nombre) VALUES
    (1, 'Tarjeta'),
    (2, 'Yape'),
    (3, 'Plin'),
    (4, 'Transferencia');
SET IDENTITY_INSERT MetodoPago OFF;

-- Universidades
SET IDENTITY_INSERT Universidad ON;
INSERT INTO Universidad (id_universidad, nombre, siglas, tipo_gestion, ciudad) VALUES
    (1, 'Universidad Peruana de Ciencias Aplicadas', 'UPC', 'Privada', 'Lima'),
    (2, 'Pontificia Universidad Católica del Perú', 'PUCP', 'Privada', 'Lima'),
    (3, 'Universidad Nacional de Ingeniería', 'UNI', 'Pública', 'Lima'),
    (4, 'Universidad Nacional Mayor de San Marcos', 'UNMSM', 'Pública', 'Lima'),
    (5, 'Universidad Nacional de San Agustín de Arequipa', 'UNSA', 'Pública', 'Arequipa');
SET IDENTITY_INSERT Universidad OFF;

-- Carreras
SET IDENTITY_INSERT Carrera ON;
INSERT INTO Carrera (id_carrera, id_universidad, nombre, facultad) VALUES
    (1, 1, 'Ingeniería de Software', 'Facultad de Ingeniería'),
    (2, 1, 'Administración de Empresas', 'Facultad de Negocios'),
    (3, 2, 'Ingeniería Industrial', 'Facultad de Ciencias e Ingeniería'),
    (4, 2, 'Derecho', 'Facultad de Derecho'),
    (5, 3, 'Ingeniería Civil', 'Facultad de Ingeniería Civil'),
    (6, 4, 'Psicología', 'Facultad de Psicología'),
    (7, 5, 'Ingeniería Industrial', 'Facultad de Ingeniería de Producción y Servicios'),
    (8, 1, 'Ingeniería de Sistemas de Información', 'Facultad de Ingeniería');
SET IDENTITY_INSERT Carrera OFF;

-- Cursos
SET IDENTITY_INSERT Curso ON;
INSERT INTO Curso (id_curso, id_carrera, codigo, nombre, ciclo, creditos) VALUES
    (1, 1, 'MA262', 'Cálculo I', 2, 5),
    (2, 1, 'FI101', 'Física I', 3, 4),
    (3, 1, 'MA264', 'Matemática Discreta', 3, 4),
    (4, 1, '1ASI0787', 'Base de Datos', 4, 4),
    (5, 2, 'AD201', 'Contabilidad Financiera', 3, 4),
    (6, 2, 'AD305', 'Estadística para los Negocios', 4, 4),
    (7, 3, 'IND210', 'Estadística Inferencial', 4, 4),
    (8, 4, 'DER110', 'Derecho Civil I', 2, 4),
    (9, 5, 'CIV220', 'Estática', 3, 5),
    (10, 6, 'PSI150', 'Estadística Aplicada a la Psicología', 3, 4),
    (11, 7, 'IND101', 'Cálculo Diferencial', 1, 5),
    (12, 8, 'SI230', 'Programación Orientada a Objetos', 3, 4);
SET IDENTITY_INSERT Curso OFF;

-- Alumnos (datos ficticios)
SET IDENTITY_INSERT Alumno ON;
INSERT INTO Alumno (id_alumno, id_carrera, nombres, apellidos, dni, correo, telefono, fecha_nacimiento, ciclo_actual, fecha_registro, estado) VALUES
    (1, 1, 'Lucía', 'Fernández Ríos', '71234561', 'lucia.fernandez@alumno.tutorup.pe', '987654321', '2005-03-14', 3, '2026-08-20', 'Activo'),
    (2, 1, 'Diego', 'Mendoza Salas', '71234562', 'diego.mendoza@alumno.tutorup.pe', '912345678', '2006-07-02', 2, '2026-08-21', 'Activo'),
    (3, 8, 'Valeria', 'Castro Núñez', '71234563', 'valeria.castro@alumno.tutorup.pe', NULL, '2005-11-23', 3, '2026-08-22', 'Activo'),
    (4, 2, 'Andrés', 'Paredes Quispe', '71234564', 'andres.paredes@alumno.tutorup.pe', '934567812', '2004-01-30', 5, '2026-08-25', 'Activo'),
    (5, 3, 'Camila', 'Torres Huamán', '71234565', 'camila.torres@alumno.tutorup.pe', '945612378', '2005-05-17', 4, '2026-08-26', 'Activo'),
    (6, 4, 'Sebastián', 'Rojas Vega', '71234566', 'sebastian.rojas@alumno.tutorup.pe', '956781234', '2006-09-09', 2, '2026-08-28', 'Activo'),
    (7, 5, 'Mariana', 'Gutiérrez León', '71234567', 'mariana.gutierrez@alumno.tutorup.pe', '967812345', '2005-02-11', 3, '2026-09-01', 'Activo'),
    (8, 5, 'José', 'Ramírez Chávez', '71234568', 'jose.ramirez@alumno.tutorup.pe', '978123456', '2004-12-05', 5, '2026-09-02', 'Activo'),
    (9, 6, 'Daniela', 'Flores Campos', '71234569', 'daniela.flores@alumno.tutorup.pe', '989234567', '2006-04-21', 3, '2026-09-03', 'Activo'),
    (10, 6, 'Renzo', 'Vargas Medina', '71234570', 'renzo.vargas@alumno.tutorup.pe', NULL, '2005-08-13', 3, '2026-09-05', 'Activo'),
    (11, 7, 'Ana Lucía', 'Choque Mamani', '71234571', 'analucia.choque@alumno.tutorup.pe', '951234567', '2007-01-08', 1, '2026-09-08', 'Activo'),
    (12, 7, 'Fabricio', 'Apaza Condori', '71234572', 'fabricio.apaza@alumno.tutorup.pe', '952345678', '2006-10-19', 1, '2026-09-10', 'Activo'),
    (13, 1, 'Gabriela', 'Soto Linares', '71234573', 'gabriela.soto@alumno.tutorup.pe', '913456789', '2006-06-27', 2, '2026-09-12', 'Activo'),
    (14, 3, 'Matías', 'Herrera Bustamante', '71234574', 'matias.herrera@alumno.tutorup.pe', '924567891', '2004-03-03', 6, '2026-09-15', 'Activo'),
    (15, 2, 'Sofía', 'Delgado Cárdenas', '71234575', 'sofia.delgado@alumno.tutorup.pe', '935678912', '2005-12-12', 4, '2026-09-20', 'Inactivo');
SET IDENTITY_INSERT Alumno OFF;

-- Administradores
SET IDENTITY_INSERT Administrador ON;
INSERT INTO Administrador (id_administrador, nombres, apellidos, correo, fecha_registro) VALUES
    (1, 'Carla', 'Morales Pinto', 'carla.morales@tutorup.pe', '2026-07-01'),
    (2, 'Jorge', 'Salazar Ibáñez', 'jorge.salazar@tutorup.pe', '2026-07-01');
SET IDENTITY_INSERT Administrador OFF;

-- Tutores (6 aprobados, 1 pendiente, 1 rechazado)
SET IDENTITY_INSERT Tutor ON;
INSERT INTO Tutor (id_tutor, id_administrador, nombres, apellidos, dni, correo, telefono, tipo_tutor, descripcion, estado_validacion, fecha_validacion, fecha_registro) VALUES
    (1, 1, 'Ricardo', 'Palacios Gómez', '45678901', 'ricardo.palacios@tutor.tutorup.pe', '998877665', 'Profesional', 'Ingeniero civil con 6 años de experiencia dictando Cálculo, Física y Estática.', 'Aprobado', '2026-08-05', '2026-08-01'),
    (2, 1, 'Natalia', 'Vílchez Ortiz', '72345678', 'natalia.vilchez@tutor.tutorup.pe', '987123654', 'Alumno destacado', 'Estudiante de 9.º ciclo de Ingeniería de Software, quinto superior y asistente de cátedra.', 'Aprobado', '2026-08-06', '2026-08-02'),
    (3, 2, 'Martín', 'Cueva Rosales', '46789012', 'martin.cueva@tutor.tutorup.pe', '976543210', 'Profesional', 'Contador público colegiado, docente de Contabilidad y Estadística.', 'Aprobado', '2026-08-10', '2026-08-04'),
    (4, 2, 'Paola', 'Benites Arce', '73456789', 'paola.benites@tutor.tutorup.pe', '965432109', 'Alumno destacado', 'Estudiante de Derecho del tercio superior, asistente de cátedra de Derecho Civil.', 'Aprobado', '2026-08-12', '2026-08-08'),
    (5, 1, 'Luis', 'Huanca Ticona', '74567890', 'luis.huanca@tutor.tutorup.pe', '954321098', 'Alumno destacado', 'Estudiante de Ingeniería Industrial, tercio superior en Cálculo y Estadística.', 'Aprobado', '2026-08-20', '2026-08-15'),
    (6, 2, 'Elena', 'Sánchez Puente', '47890123', 'elena.sanchez@tutor.tutorup.pe', '943210987', 'Profesional', 'Psicóloga con maestría en Estadística aplicada.', 'Aprobado', '2026-08-22', '2026-08-18'),
    (7, NULL, 'Kevin', 'Lozano Prado', '75678901', 'kevin.lozano@tutor.tutorup.pe', NULL, 'Alumno destacado', 'Estudiante de 7.º ciclo de Ingeniería Civil.', 'Pendiente', NULL, '2026-11-20'),
    (8, 1, 'Rodrigo', 'Aguirre Bravo', '76789012', 'rodrigo.aguirre@tutor.tutorup.pe', '932109876', 'Alumno destacado', 'Postuló sin adjuntar constancia de notas.', 'Rechazado', '2026-09-02', '2026-08-30');
SET IDENTITY_INSERT Tutor OFF;

-- Oferta de cursos de cada tutor
SET IDENTITY_INSERT TutorCurso ON;
INSERT INTO TutorCurso (id_tutor_curso, id_tutor, id_curso, precio_hora, modalidad, activo) VALUES
    (1, 1, 1, 45.00, 'Ambas', 1),
    (2, 1, 2, 45.00, 'Ambas', 1),
    (3, 1, 9, 50.00, 'Presencial', 1),
    (4, 2, 3, 35.00, 'Virtual', 1),
    (5, 2, 4, 40.00, 'Virtual', 1),
    (6, 2, 12, 35.00, 'Virtual', 1),
    (7, 3, 5, 40.00, 'Ambas', 1),
    (8, 3, 6, 40.00, 'Virtual', 1),
    (9, 4, 8, 30.00, 'Presencial', 1),
    (10, 5, 11, 30.00, 'Ambas', 1),
    (11, 5, 7, 35.00, 'Virtual', 1),
    (12, 6, 10, 45.00, 'Virtual', 1),
    (13, 6, 6, 45.00, 'Virtual', 0),
    (14, 1, 11, 40.00, 'Virtual', 1);
SET IDENTITY_INSERT TutorCurso OFF;

-- Disponibilidad semanal (1 = lunes)
SET IDENTITY_INSERT Disponibilidad ON;
INSERT INTO Disponibilidad (id_disponibilidad, id_tutor, dia_semana, hora_inicio, hora_fin) VALUES
    (1, 1, 1, '18:00', '22:00'),
    (2, 1, 3, '18:00', '22:00'),
    (3, 1, 6, '09:00', '13:00'),
    (4, 2, 2, '19:00', '23:00'),
    (5, 2, 4, '19:00', '23:00'),
    (6, 2, 7, '15:00', '19:00'),
    (7, 3, 1, '08:00', '12:00'),
    (8, 3, 5, '17:00', '21:00'),
    (9, 4, 2, '14:00', '18:00'),
    (10, 4, 4, '14:00', '18:00'),
    (11, 5, 1, '16:00', '20:00'),
    (12, 5, 3, '16:00', '20:00'),
    (13, 5, 6, '10:00', '14:00'),
    (14, 6, 3, '19:00', '22:00'),
    (15, 6, 5, '19:00', '22:00'),
    (16, 7, 6, '08:00', '12:00');
SET IDENTITY_INSERT Disponibilidad OFF;

-- Sesiones del ciclo 2026-20
SET IDENTITY_INSERT Sesion ON;
INSERT INTO Sesion (id_sesion, id_tutor_curso, fecha, hora_inicio, hora_fin, modalidad, cupo_maximo, enlace_virtual, lugar, estado) VALUES
    (1, 1, '2026-09-14', '18:00', '20:00', 'Virtual', 1, 'https://meet.tutorup.pe/s/0001', NULL, 'Completada'),
    (2, 1, '2026-09-23', '18:00', '20:00', 'Presencial', 4, NULL, 'UPC Sede Monterrico, Pabellón I, aula I-305', 'Completada'),
    (3, 4, '2026-09-29', '19:00', '21:00', 'Virtual', 3, 'https://meet.tutorup.pe/s/0003', NULL, 'Completada'),
    (4, 5, '2026-10-08', '19:00', '21:00', 'Virtual', 5, 'https://meet.tutorup.pe/s/0004', NULL, 'Completada'),
    (5, 7, '2026-10-12', '08:00', '10:00', 'Presencial', 2, NULL, 'Biblioteca UPC San Isidro, sala de estudio 2', 'Completada'),
    (6, 9, '2026-10-13', '14:00', '16:00', 'Presencial', 3, NULL, 'PUCP, Biblioteca Central, sala grupal 4', 'Completada'),
    (7, 3, '2026-10-17', '09:00', '11:00', 'Presencial', 3, NULL, 'UNI, Facultad de Ingeniería Civil, aula A1-201', 'Completada'),
    (8, 10, '2026-10-19', '16:00', '18:00', 'Virtual', 4, 'https://meet.tutorup.pe/s/0008', NULL, 'Completada'),
    (9, 12, '2026-10-21', '19:00', '21:00', 'Virtual', 4, 'https://meet.tutorup.pe/s/0009', NULL, 'Completada'),
    (10, 2, '2026-10-26', '18:00', '20:00', 'Virtual', 1, 'https://meet.tutorup.pe/s/0010', NULL, 'Cancelada'),
    (11, 11, '2026-11-04', '16:00', '18:00', 'Virtual', 3, 'https://meet.tutorup.pe/s/0011', NULL, 'Completada'),
    (12, 8, '2026-11-06', '17:00', '19:00', 'Virtual', 3, 'https://meet.tutorup.pe/s/0012', NULL, 'Completada'),
    (13, 5, '2026-11-12', '19:00', '21:00', 'Virtual', 5, 'https://meet.tutorup.pe/s/0013', NULL, 'Completada'),
    (14, 1, '2026-11-21', '09:00', '11:00', 'Presencial', 4, NULL, 'UPC Sede Monterrico, Pabellón I, aula I-305', 'Completada'),
    (15, 4, '2026-11-26', '19:00', '21:00', 'Virtual', 3, 'https://meet.tutorup.pe/s/0015', NULL, 'Programada'),
    (16, 10, '2026-11-30', '16:00', '18:00', 'Presencial', 5, NULL, 'UNSA, Biblioteca de Ingenierías, sala 3', 'Programada'),
    (17, 5, '2026-12-03', '19:00', '21:00', 'Virtual', 5, 'https://meet.tutorup.pe/s/0017', NULL, 'Programada'),
    (18, 9, '2026-12-03', '14:00', '16:00', 'Presencial', 3, NULL, 'PUCP, Biblioteca Central, sala grupal 4', 'Programada'),
    (19, 12, '2026-12-02', '19:00', '21:00', 'Virtual', 4, 'https://meet.tutorup.pe/s/0019', NULL, 'Programada'),
    (20, 3, '2026-12-05', '09:00', '12:00', 'Presencial', 3, NULL, 'UNI, Facultad de Ingeniería Civil, aula A1-201', 'Programada');
SET IDENTITY_INSERT Sesion OFF;

-- Reservas
SET IDENTITY_INSERT Reserva ON;
INSERT INTO Reserva (id_reserva, id_sesion, id_alumno, fecha_reserva, estado, cancelado_por, motivo_cancelacion, fecha_cancelacion, monto_reembolso) VALUES
    (1, 1, 1, '2026-09-11 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (2, 2, 1, '2026-09-20 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (3, 2, 2, '2026-09-20 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (4, 2, 13, '2026-09-20 20:20:00', 'No asistió', NULL, NULL, NULL, NULL),
    (5, 3, 2, '2026-09-26 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (6, 3, 13, '2026-09-26 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (7, 4, 1, '2026-10-05 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (8, 4, 3, '2026-10-05 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (9, 4, 13, '2026-10-05 20:20:00', 'Completada', NULL, NULL, NULL, NULL),
    (10, 5, 4, '2026-10-09 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (11, 5, 15, '2026-10-09 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (12, 6, 6, '2026-10-10 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (13, 7, 7, '2026-10-14 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (14, 7, 8, '2026-10-14 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (15, 8, 11, '2026-10-16 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (16, 8, 12, '2026-10-16 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (17, 9, 9, '2026-10-18 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (18, 9, 10, '2026-10-18 20:10:00', 'No asistió', NULL, NULL, NULL, NULL),
    (19, 10, 2, '2026-10-23 20:00:00', 'Cancelada', 'Tutor', 'El tutor tuvo un problema de salud y no pudo dictar.', '2026-10-25 10:00:00', 90.00),
    (20, 11, 5, '2026-11-01 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (21, 11, 14, '2026-11-01 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (22, 12, 4, '2026-11-03 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (23, 12, 15, '2026-11-03 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (24, 13, 1, '2026-11-09 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (25, 13, 3, '2026-11-09 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (26, 13, 13, '2026-11-09 20:20:00', 'Cancelada', 'Alumno', 'Cruce con una práctica calificada.', '2026-11-12 15:00:00', 0.00),
    (27, 14, 2, '2026-11-18 20:00:00', 'Completada', NULL, NULL, NULL, NULL),
    (28, 14, 13, '2026-11-18 20:10:00', 'Completada', NULL, NULL, NULL, NULL),
    (29, 14, 1, '2026-11-18 20:20:00', 'Cancelada', 'Alumno', 'Viaje familiar el fin de semana.', '2026-11-19 08:00:00', 90.00),
    (30, 15, 2, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (31, 15, 13, '2026-11-22 20:10:00', 'Pendiente', NULL, NULL, NULL, NULL),
    (32, 16, 11, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (33, 16, 12, '2026-11-22 20:10:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (34, 17, 1, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (35, 17, 3, '2026-11-22 20:10:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (36, 17, 13, '2026-11-22 20:20:00', 'Pendiente', NULL, NULL, NULL, NULL),
    (37, 18, 6, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (38, 19, 9, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (39, 19, 10, '2026-11-22 20:10:00', 'Cancelada', 'Alumno', 'Ya no necesita la tutoría: aprobó la práctica.', '2026-11-23 18:00:00', 90.00),
    (40, 20, 7, '2026-11-22 20:00:00', 'Confirmada', NULL, NULL, NULL, NULL),
    (41, 20, 8, '2026-11-22 20:10:00', 'Confirmada', NULL, NULL, NULL, NULL);
SET IDENTITY_INSERT Reserva OFF;

-- Pagos (comisión de TutorUP: 15 %)
SET IDENTITY_INSERT Pago ON;
INSERT INTO Pago (id_pago, id_reserva, id_metodo_pago, monto, comision, fecha_pago, estado) VALUES
    (1, 1, 2, 90.00, 13.50, '2026-09-11 20:05:00', 'Pagado'),
    (2, 2, 2, 90.00, 13.50, '2026-09-20 20:05:00', 'Pagado'),
    (3, 3, 2, 90.00, 13.50, '2026-09-20 20:15:00', 'Pagado'),
    (4, 4, 2, 90.00, 13.50, '2026-09-20 20:25:00', 'Pagado'),
    (5, 5, 2, 70.00, 10.50, '2026-09-26 20:05:00', 'Pagado'),
    (6, 6, 2, 70.00, 10.50, '2026-09-26 20:15:00', 'Pagado'),
    (7, 7, 2, 80.00, 12.00, '2026-10-05 20:05:00', 'Pagado'),
    (8, 8, 1, 80.00, 12.00, '2026-10-05 20:15:00', 'Pagado'),
    (9, 9, 2, 80.00, 12.00, '2026-10-05 20:25:00', 'Pagado'),
    (10, 10, 4, 80.00, 12.00, '2026-10-09 20:05:00', 'Pagado'),
    (11, 11, 4, 80.00, 12.00, '2026-10-09 20:15:00', 'Pagado'),
    (12, 12, 3, 60.00, 9.00, '2026-10-10 20:05:00', 'Pagado'),
    (13, 13, 2, 100.00, 15.00, '2026-10-14 20:05:00', 'Pagado'),
    (14, 14, 2, 100.00, 15.00, '2026-10-14 20:15:00', 'Pagado'),
    (15, 15, 2, 60.00, 9.00, '2026-10-16 20:05:00', 'Pagado'),
    (16, 16, 3, 60.00, 9.00, '2026-10-16 20:15:00', 'Pagado'),
    (17, 17, 3, 90.00, 13.50, '2026-10-18 20:05:00', 'Pagado'),
    (18, 18, 2, 90.00, 13.50, '2026-10-18 20:15:00', 'Pagado'),
    (19, 19, 2, 90.00, 13.50, '2026-10-23 20:05:00', 'Reembolsado'),
    (20, 20, 1, 70.00, 10.50, '2026-11-01 20:05:00', 'Pagado'),
    (21, 21, 1, 70.00, 10.50, '2026-11-01 20:15:00', 'Pagado'),
    (22, 22, 4, 80.00, 12.00, '2026-11-03 20:05:00', 'Pagado'),
    (23, 23, 4, 80.00, 12.00, '2026-11-03 20:15:00', 'Pagado'),
    (24, 24, 2, 80.00, 12.00, '2026-11-09 20:05:00', 'Pagado'),
    (25, 25, 1, 80.00, 12.00, '2026-11-09 20:15:00', 'Pagado'),
    (26, 26, 2, 80.00, 12.00, '2026-11-09 20:25:00', 'Pagado'),
    (27, 27, 2, 90.00, 13.50, '2026-11-18 20:05:00', 'Pagado'),
    (28, 28, 2, 90.00, 13.50, '2026-11-18 20:15:00', 'Pagado'),
    (29, 29, 2, 90.00, 13.50, '2026-11-18 20:25:00', 'Reembolsado'),
    (30, 30, 2, 70.00, 10.50, '2026-11-22 20:05:00', 'Pagado'),
    (31, 32, 2, 60.00, 9.00, '2026-11-22 20:05:00', 'Pagado'),
    (32, 33, 3, 60.00, 9.00, '2026-11-22 20:15:00', 'Pagado'),
    (33, 34, 2, 80.00, 12.00, '2026-11-22 20:05:00', 'Pagado'),
    (34, 35, 1, 80.00, 12.00, '2026-11-22 20:15:00', 'Pagado'),
    (35, 36, 2, 80.00, 12.00, '2026-11-22 20:25:00', 'Pendiente'),
    (36, 37, 3, 60.00, 9.00, '2026-11-22 20:05:00', 'Pagado'),
    (37, 38, 3, 90.00, 13.50, '2026-11-22 20:05:00', 'Pagado'),
    (38, 39, 2, 90.00, 13.50, '2026-11-22 20:15:00', 'Reembolsado'),
    (39, 40, 2, 150.00, 22.50, '2026-11-22 20:05:00', 'Pagado'),
    (40, 41, 2, 150.00, 22.50, '2026-11-22 20:15:00', 'Pagado');
SET IDENTITY_INSERT Pago OFF;

-- Calificaciones de alumnos y tutores
SET IDENTITY_INSERT Calificacion ON;
INSERT INTO Calificacion (id_calificacion, id_reserva, autor, puntuacion, comentario, fecha, visible) VALUES
    (1, 1, 'Alumno', 5, 'Explica con mucha paciencia y resolvimos todos los ejercicios de la práctica.', '2026-09-15 20:00:00', 1),
    (2, 2, 'Alumno', 5, 'Muy clara la explicación, por fin entendí el tema.', '2026-09-24 20:00:00', 1),
    (3, 2, 'Tutor', 5, 'Alumno muy comprometido, llegó con dudas preparadas.', '2026-09-24 21:00:00', 1),
    (4, 3, 'Alumno', 4, 'Buena sesión, aunque faltó tiempo para el último tema.', '2026-09-24 20:00:00', 1),
    (5, 5, 'Alumno', 5, 'Excelente material y muy puntual.', '2026-09-30 21:00:00', 1),
    (6, 6, 'Alumno', 4, 'Me ayudó bastante para el parcial.', '2026-09-30 21:00:00', 1),
    (7, 6, 'Tutor', 4, 'Participó bien; le falta practicar más ejercicios.', '2026-09-30 22:00:00', 1),
    (8, 7, 'Alumno', 3, 'La explicación fue buena, pero la conexión se cortó varias veces.', '2026-10-09 21:00:00', 1),
    (9, 8, 'Alumno', 5, NULL, '2026-10-09 21:00:00', 1),
    (10, 8, 'Tutor', 5, NULL, '2026-10-09 22:00:00', 1),
    (11, 9, 'Alumno', 5, 'Explica con mucha paciencia y resolvimos todos los ejercicios de la práctica.', '2026-10-09 21:00:00', 1),
    (12, 10, 'Alumno', 5, 'Muy clara la explicación, por fin entendí el tema.', '2026-10-13 10:00:00', 1),
    (13, 10, 'Tutor', 5, 'Alumno muy comprometido, llegó con dudas preparadas.', '2026-10-13 11:00:00', 1),
    (14, 11, 'Alumno', 1, 'Comentario retirado por lenguaje ofensivo.', '2026-10-13 10:00:00', 0),
    (15, 12, 'Alumno', 5, 'Excelente material y muy puntual.', '2026-10-14 16:00:00', 1),
    (16, 12, 'Tutor', 4, 'Participó bien; le falta practicar más ejercicios.', '2026-10-14 17:00:00', 1),
    (17, 13, 'Alumno', 4, 'Me ayudó bastante para el parcial.', '2026-10-18 11:00:00', 1),
    (18, 14, 'Alumno', 3, 'La explicación fue buena, pero la conexión se cortó varias veces.', '2026-10-18 11:00:00', 1),
    (19, 14, 'Tutor', 5, NULL, '2026-10-18 12:00:00', 1),
    (20, 15, 'Alumno', 5, NULL, '2026-10-20 18:00:00', 1),
    (21, 16, 'Alumno', 5, 'Explica con mucha paciencia y resolvimos todos los ejercicios de la práctica.', '2026-10-20 18:00:00', 1),
    (22, 16, 'Tutor', 5, 'Alumno muy comprometido, llegó con dudas preparadas.', '2026-10-20 19:00:00', 1),
    (23, 17, 'Alumno', 5, 'Muy clara la explicación, por fin entendí el tema.', '2026-10-22 21:00:00', 1),
    (24, 20, 'Alumno', 4, 'Buena sesión, aunque faltó tiempo para el último tema.', '2026-11-05 18:00:00', 1),
    (25, 20, 'Tutor', 4, 'Participó bien; le falta practicar más ejercicios.', '2026-11-05 19:00:00', 1),
    (26, 21, 'Alumno', 5, 'Excelente material y muy puntual.', '2026-11-05 18:00:00', 1),
    (27, 22, 'Alumno', 4, 'Me ayudó bastante para el parcial.', '2026-11-07 19:00:00', 1),
    (28, 22, 'Tutor', 5, NULL, '2026-11-07 20:00:00', 1),
    (29, 23, 'Alumno', 3, 'La explicación fue buena, pero la conexión se cortó varias veces.', '2026-11-07 19:00:00', 1),
    (30, 24, 'Alumno', 5, NULL, '2026-11-13 21:00:00', 1),
    (31, 24, 'Tutor', 5, 'Alumno muy comprometido, llegó con dudas preparadas.', '2026-11-13 22:00:00', 1),
    (32, 25, 'Alumno', 5, 'Explica con mucha paciencia y resolvimos todos los ejercicios de la práctica.', '2026-11-13 21:00:00', 1),
    (33, 27, 'Alumno', 5, 'Muy clara la explicación, por fin entendí el tema.', '2026-11-22 11:00:00', 1),
    (34, 28, 'Alumno', 4, 'Buena sesión, aunque faltó tiempo para el último tema.', '2026-11-22 11:00:00', 1),
    (35, 28, 'Tutor', 4, 'Participó bien; le falta practicar más ejercicios.', '2026-11-22 12:00:00', 1);
SET IDENTITY_INSERT Calificacion OFF;

-- Material de las sesiones
SET IDENTITY_INSERT Material ON;
INSERT INTO Material (id_material, id_sesion, titulo, tipo, url, fecha_subida) VALUES
    (1, 1, 'Límites y continuidad: ejercicios resueltos', 'PDF', 'https://drive.tutorup.pe/material/0001/limites-continuidad.pdf', '2026-09-14 21:00:00'),
    (2, 2, 'Derivadas: separata de práctica', 'Ejercicios', 'https://drive.tutorup.pe/material/0002/derivadas-practica.pdf', '2026-09-23 21:00:00'),
    (3, 2, 'Pizarra de la sesión', 'Enlace', 'https://drive.tutorup.pe/material/0002/pizarra-calculo-0923', '2026-09-23 21:00:00'),
    (4, 3, 'Lógica proposicional y conjuntos', 'Presentación', 'https://drive.tutorup.pe/material/0003/logica-conjuntos.pptx', '2026-09-29 22:00:00'),
    (5, 4, 'Normalización hasta 3FN', 'Presentación', 'https://drive.tutorup.pe/material/0004/normalizacion-3fn.pptx', '2026-10-08 22:00:00'),
    (6, 4, 'Grabación de la sesión', 'Video', 'https://drive.tutorup.pe/material/0004/grabacion-bd-1008.mp4', '2026-10-08 22:00:00'),
    (7, 5, 'Asientos contables básicos', 'PDF', 'https://drive.tutorup.pe/material/0005/asientos-contables.pdf', '2026-10-12 11:00:00'),
    (8, 6, 'Acto jurídico: casos prácticos', 'PDF', 'https://drive.tutorup.pe/material/0006/acto-juridico-casos.pdf', '2026-10-13 17:00:00'),
    (9, 7, 'Equilibrio de cuerpos rígidos', 'Ejercicios', 'https://drive.tutorup.pe/material/0007/equilibrio-rigidos.pdf', '2026-10-17 12:00:00'),
    (10, 8, 'Regla de la cadena', 'PDF', 'https://drive.tutorup.pe/material/0008/regla-cadena.pdf', '2026-10-19 19:00:00'),
    (11, 9, 'Pruebas de hipótesis en Psicología', 'Presentación', 'https://drive.tutorup.pe/material/0009/pruebas-hipotesis.pptx', '2026-10-21 22:00:00'),
    (12, 11, 'Intervalos de confianza', 'PDF', 'https://drive.tutorup.pe/material/0011/intervalos-confianza.pdf', '2026-11-04 19:00:00'),
    (13, 12, 'Distribución normal: ejercicios', 'Ejercicios', 'https://drive.tutorup.pe/material/0012/distribucion-normal.xlsx', '2026-11-06 20:00:00'),
    (14, 13, 'Consultas SQL con JOIN', 'Video', 'https://drive.tutorup.pe/material/0013/grabacion-bd-1112.mp4', '2026-11-12 22:00:00'),
    (15, 14, 'Integrales: repaso para el final', 'PDF', 'https://drive.tutorup.pe/material/0014/integrales-repaso.pdf', '2026-11-21 12:00:00'),
    (16, 15, 'Grafos y árboles: guía previa', 'PDF', 'https://drive.tutorup.pe/material/0015/grafos-arboles.pdf', '2026-11-24 07:00:00');
SET IDENTITY_INSERT Material OFF;

COMMIT TRANSACTION;
GO

PRINT 'Carga de datos de TutorUP completada.';
GO
