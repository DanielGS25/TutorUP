/* ============================================================
   TutorUP - Script completo de SQL Server (TF1)
   Ejecutar completo en SQL Server Management Studio (F5).
   Contiene, en orden:
     PARTE 1: 01_creacion_tutorup.sql        Creación: base de datos, 14 tablas, restricciones e índices
     PARTE 2: 02_carga_tutorup.sql           Carga de datos de prueba
     PARTE 3: 03_verificacion_tutorup.sql    Verificación de la carga y de las restricciones
     PARTE 4: 04_consultas_tutorup.sql       Consultas, procedimientos almacenados y funciones (sección 4.4.1)
   ============================================================ */

/* ===================== PARTE 1: 01_creacion_tutorup.sql ===================== */
/* ============================================================
   TutorUP - Script de creación de la base de datos relacional
   SGBD: Microsoft SQL Server 2022 / 2025
   Modelo físico v2.0 (14 tablas). Se puede ejecutar varias veces:
   elimina las tablas existentes y las vuelve a crear.
   ============================================================ */

IF DB_ID('TutorUP') IS NULL
    CREATE DATABASE TutorUP;
GO
USE TutorUP;
GO

/* ---------- Eliminar tablas (de hijas a padres) ---------- */
DROP TABLE IF EXISTS Material;
DROP TABLE IF EXISTS Calificacion;
DROP TABLE IF EXISTS Pago;
DROP TABLE IF EXISTS Reserva;
DROP TABLE IF EXISTS Sesion;
DROP TABLE IF EXISTS Disponibilidad;
DROP TABLE IF EXISTS TutorCurso;
DROP TABLE IF EXISTS Tutor;
DROP TABLE IF EXISTS Administrador;
DROP TABLE IF EXISTS Alumno;
DROP TABLE IF EXISTS Curso;
DROP TABLE IF EXISTS Carrera;
DROP TABLE IF EXISTS Universidad;
DROP TABLE IF EXISTS MetodoPago;
GO

/* ============================================================
   1. Catálogos y estructura académica
   ============================================================ */
CREATE TABLE Universidad (
    id_universidad INT IDENTITY(1,1) NOT NULL,
    nombre         VARCHAR(120) NOT NULL,
    siglas         VARCHAR(15)  NOT NULL,
    tipo_gestion   VARCHAR(10)  NOT NULL,
    ciudad         VARCHAR(60)  NOT NULL,
    CONSTRAINT PK_Universidad PRIMARY KEY (id_universidad),
    CONSTRAINT UQ_Universidad_nombre UNIQUE (nombre),
    CONSTRAINT CK_Universidad_tipo_gestion CHECK (tipo_gestion IN ('Pública', 'Privada'))
);

CREATE TABLE Carrera (
    id_carrera     INT IDENTITY(1,1) NOT NULL,
    id_universidad INT          NOT NULL,
    nombre         VARCHAR(100) NOT NULL,
    facultad       VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Carrera PRIMARY KEY (id_carrera),
    CONSTRAINT FK_Carrera_Universidad FOREIGN KEY (id_universidad) REFERENCES Universidad (id_universidad),
    CONSTRAINT UQ_Carrera_universidad_nombre UNIQUE (id_universidad, nombre)
);

CREATE TABLE Curso (
    id_curso   INT IDENTITY(1,1) NOT NULL,
    id_carrera INT          NOT NULL,
    codigo     VARCHAR(15)  NOT NULL,
    nombre     VARCHAR(100) NOT NULL,
    ciclo      TINYINT      NOT NULL,
    creditos   TINYINT      NOT NULL,
    CONSTRAINT PK_Curso PRIMARY KEY (id_curso),
    CONSTRAINT FK_Curso_Carrera FOREIGN KEY (id_carrera) REFERENCES Carrera (id_carrera),
    CONSTRAINT UQ_Curso_carrera_codigo UNIQUE (id_carrera, codigo),
    CONSTRAINT CK_Curso_ciclo CHECK (ciclo BETWEEN 1 AND 12),
    CONSTRAINT CK_Curso_creditos CHECK (creditos BETWEEN 1 AND 10)
);

CREATE TABLE MetodoPago (
    id_metodo_pago INT IDENTITY(1,1) NOT NULL,
    nombre         VARCHAR(30) NOT NULL,
    activo         BIT         NOT NULL CONSTRAINT DF_MetodoPago_activo DEFAULT (1),
    CONSTRAINT PK_MetodoPago PRIMARY KEY (id_metodo_pago),
    CONSTRAINT UQ_MetodoPago_nombre UNIQUE (nombre)
);
GO

/* ============================================================
   2. Usuarios de la plataforma
   ============================================================ */
CREATE TABLE Alumno (
    id_alumno        INT IDENTITY(1,1) NOT NULL,
    id_carrera       INT          NOT NULL,
    nombres          VARCHAR(60)  NOT NULL,
    apellidos        VARCHAR(60)  NOT NULL,
    dni              CHAR(8)      NOT NULL,
    correo           VARCHAR(100) NOT NULL,
    telefono         CHAR(9)      NULL,
    fecha_nacimiento DATE         NOT NULL,
    ciclo_actual     TINYINT      NOT NULL,
    fecha_registro   DATE         NOT NULL CONSTRAINT DF_Alumno_fecha_registro DEFAULT (CAST(GETDATE() AS DATE)),
    estado           VARCHAR(10)  NOT NULL CONSTRAINT DF_Alumno_estado DEFAULT ('Activo'),
    CONSTRAINT PK_Alumno PRIMARY KEY (id_alumno),
    CONSTRAINT FK_Alumno_Carrera FOREIGN KEY (id_carrera) REFERENCES Carrera (id_carrera),
    CONSTRAINT UQ_Alumno_dni UNIQUE (dni),
    CONSTRAINT UQ_Alumno_correo UNIQUE (correo),
    CONSTRAINT CK_Alumno_dni CHECK (dni LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Alumno_telefono CHECK (telefono IS NULL OR telefono LIKE '9[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Alumno_correo CHECK (correo LIKE '%_@_%._%'),
    CONSTRAINT CK_Alumno_ciclo CHECK (ciclo_actual BETWEEN 1 AND 12),
    CONSTRAINT CK_Alumno_estado CHECK (estado IN ('Activo', 'Inactivo'))
);

CREATE TABLE Administrador (
    id_administrador INT IDENTITY(1,1) NOT NULL,
    nombres          VARCHAR(60)  NOT NULL,
    apellidos        VARCHAR(60)  NOT NULL,
    correo           VARCHAR(100) NOT NULL,
    fecha_registro   DATE         NOT NULL CONSTRAINT DF_Administrador_fecha_registro DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_Administrador PRIMARY KEY (id_administrador),
    CONSTRAINT UQ_Administrador_correo UNIQUE (correo),
    CONSTRAINT CK_Administrador_correo CHECK (correo LIKE '%_@_%._%')
);

CREATE TABLE Tutor (
    id_tutor          INT IDENTITY(1,1) NOT NULL,
    id_administrador  INT          NULL,
    nombres           VARCHAR(60)  NOT NULL,
    apellidos         VARCHAR(60)  NOT NULL,
    dni               CHAR(8)      NOT NULL,
    correo            VARCHAR(100) NOT NULL,
    telefono          CHAR(9)      NULL,
    tipo_tutor        VARCHAR(20)  NOT NULL,
    descripcion       VARCHAR(300) NULL,
    estado_validacion VARCHAR(10)  NOT NULL CONSTRAINT DF_Tutor_estado_validacion DEFAULT ('Pendiente'),
    fecha_validacion  DATE         NULL,
    fecha_registro    DATE         NOT NULL CONSTRAINT DF_Tutor_fecha_registro DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_Tutor PRIMARY KEY (id_tutor),
    CONSTRAINT FK_Tutor_Administrador FOREIGN KEY (id_administrador) REFERENCES Administrador (id_administrador),
    CONSTRAINT UQ_Tutor_dni UNIQUE (dni),
    CONSTRAINT UQ_Tutor_correo UNIQUE (correo),
    CONSTRAINT CK_Tutor_dni CHECK (dni LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Tutor_telefono CHECK (telefono IS NULL OR telefono LIKE '9[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Tutor_correo CHECK (correo LIKE '%_@_%._%'),
    CONSTRAINT CK_Tutor_tipo CHECK (tipo_tutor IN ('Alumno destacado', 'Profesional')),
    CONSTRAINT CK_Tutor_estado CHECK (estado_validacion IN ('Pendiente', 'Aprobado', 'Rechazado')),
    -- Un tutor aprobado o rechazado debe tener fecha de validación y administrador; uno pendiente, ninguno.
    CONSTRAINT CK_Tutor_validacion CHECK (
        (estado_validacion = 'Pendiente' AND fecha_validacion IS NULL AND id_administrador IS NULL)
        OR (estado_validacion IN ('Aprobado', 'Rechazado') AND fecha_validacion IS NOT NULL AND id_administrador IS NOT NULL)
    )
);
GO

/* ============================================================
   3. Oferta de tutorías
   ============================================================ */
CREATE TABLE TutorCurso (
    id_tutor_curso INT IDENTITY(1,1) NOT NULL,
    id_tutor       INT          NOT NULL,
    id_curso       INT          NOT NULL,
    precio_hora    DECIMAL(8,2) NOT NULL,
    modalidad      VARCHAR(10)  NOT NULL,
    activo         BIT          NOT NULL CONSTRAINT DF_TutorCurso_activo DEFAULT (1),
    CONSTRAINT PK_TutorCurso PRIMARY KEY (id_tutor_curso),
    CONSTRAINT FK_TutorCurso_Tutor FOREIGN KEY (id_tutor) REFERENCES Tutor (id_tutor),
    CONSTRAINT FK_TutorCurso_Curso FOREIGN KEY (id_curso) REFERENCES Curso (id_curso),
    CONSTRAINT UQ_TutorCurso UNIQUE (id_tutor, id_curso),
    CONSTRAINT CK_TutorCurso_precio CHECK (precio_hora > 0),
    CONSTRAINT CK_TutorCurso_modalidad CHECK (modalidad IN ('Presencial', 'Virtual', 'Ambas'))
);

CREATE TABLE Disponibilidad (
    id_disponibilidad INT IDENTITY(1,1) NOT NULL,
    id_tutor          INT     NOT NULL,
    dia_semana        TINYINT NOT NULL,
    hora_inicio       TIME(0) NOT NULL,
    hora_fin          TIME(0) NOT NULL,
    CONSTRAINT PK_Disponibilidad PRIMARY KEY (id_disponibilidad),
    CONSTRAINT FK_Disponibilidad_Tutor FOREIGN KEY (id_tutor) REFERENCES Tutor (id_tutor),
    CONSTRAINT UQ_Disponibilidad UNIQUE (id_tutor, dia_semana, hora_inicio),
    CONSTRAINT CK_Disponibilidad_dia CHECK (dia_semana BETWEEN 1 AND 7),   -- 1 = lunes ... 7 = domingo
    CONSTRAINT CK_Disponibilidad_horas CHECK (hora_fin > hora_inicio)
);

CREATE TABLE Sesion (
    id_sesion      INT IDENTITY(1,1) NOT NULL,
    id_tutor_curso INT          NOT NULL,
    fecha          DATE         NOT NULL,
    hora_inicio    TIME(0)      NOT NULL,
    hora_fin       TIME(0)      NOT NULL,
    modalidad      VARCHAR(10)  NOT NULL,
    cupo_maximo    TINYINT      NOT NULL,
    enlace_virtual VARCHAR(200) NULL,
    lugar          VARCHAR(150) NULL,
    estado         VARCHAR(12)  NOT NULL CONSTRAINT DF_Sesion_estado DEFAULT ('Programada'),
    CONSTRAINT PK_Sesion PRIMARY KEY (id_sesion),
    CONSTRAINT FK_Sesion_TutorCurso FOREIGN KEY (id_tutor_curso) REFERENCES TutorCurso (id_tutor_curso),
    CONSTRAINT CK_Sesion_horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT CK_Sesion_modalidad CHECK (modalidad IN ('Presencial', 'Virtual')),
    -- 1 = sesión individual; de 2 a 10 = sesión grupal.
    CONSTRAINT CK_Sesion_cupo CHECK (cupo_maximo BETWEEN 1 AND 10),
    -- Una sesión virtual exige enlace y una presencial exige lugar.
    CONSTRAINT CK_Sesion_lugar CHECK (
        (modalidad = 'Virtual' AND enlace_virtual IS NOT NULL)
        OR (modalidad = 'Presencial' AND lugar IS NOT NULL)
    ),
    CONSTRAINT CK_Sesion_estado CHECK (estado IN ('Programada', 'Completada', 'Cancelada'))
);
GO

/* ============================================================
   4. Operación: reservas, pagos, calificaciones y material
   ============================================================ */
CREATE TABLE Reserva (
    id_reserva         INT IDENTITY(1,1) NOT NULL,
    id_sesion          INT          NOT NULL,
    id_alumno          INT          NOT NULL,
    fecha_reserva      DATETIME2(0) NOT NULL CONSTRAINT DF_Reserva_fecha DEFAULT (SYSDATETIME()),
    estado             VARCHAR(12)  NOT NULL CONSTRAINT DF_Reserva_estado DEFAULT ('Pendiente'),
    cancelado_por      VARCHAR(6)   NULL,
    motivo_cancelacion VARCHAR(250) NULL,
    fecha_cancelacion  DATETIME2(0) NULL,
    monto_reembolso    DECIMAL(8,2) NULL,
    CONSTRAINT PK_Reserva PRIMARY KEY (id_reserva),
    CONSTRAINT FK_Reserva_Sesion FOREIGN KEY (id_sesion) REFERENCES Sesion (id_sesion),
    CONSTRAINT FK_Reserva_Alumno FOREIGN KEY (id_alumno) REFERENCES Alumno (id_alumno),
    CONSTRAINT UQ_Reserva UNIQUE (id_sesion, id_alumno),
    CONSTRAINT CK_Reserva_estado CHECK (estado IN ('Pendiente', 'Confirmada', 'Completada', 'Cancelada', 'No asistió')),
    CONSTRAINT CK_Reserva_cancelado_por CHECK (cancelado_por IS NULL OR cancelado_por IN ('Alumno', 'Tutor')),
    -- Si la reserva está cancelada, los datos de cancelación son obligatorios; si no, deben ser nulos.
    CONSTRAINT CK_Reserva_cancelacion CHECK (
        (estado = 'Cancelada' AND cancelado_por IS NOT NULL AND motivo_cancelacion IS NOT NULL AND fecha_cancelacion IS NOT NULL)
        OR (estado <> 'Cancelada' AND cancelado_por IS NULL AND motivo_cancelacion IS NULL
            AND fecha_cancelacion IS NULL AND monto_reembolso IS NULL)
    ),
    CONSTRAINT CK_Reserva_reembolso CHECK (monto_reembolso IS NULL OR monto_reembolso >= 0),
    CONSTRAINT CK_Reserva_fecha_cancelacion CHECK (fecha_cancelacion IS NULL OR fecha_cancelacion >= fecha_reserva)
);

CREATE TABLE Pago (
    id_pago        INT IDENTITY(1,1) NOT NULL,
    id_reserva     INT          NOT NULL,
    id_metodo_pago INT          NOT NULL,
    monto          DECIMAL(8,2) NOT NULL,
    comision       DECIMAL(8,2) NOT NULL,
    fecha_pago     DATETIME2(0) NOT NULL CONSTRAINT DF_Pago_fecha DEFAULT (SYSDATETIME()),
    estado         VARCHAR(12)  NOT NULL CONSTRAINT DF_Pago_estado DEFAULT ('Pendiente'),
    CONSTRAINT PK_Pago PRIMARY KEY (id_pago),
    CONSTRAINT FK_Pago_Reserva FOREIGN KEY (id_reserva) REFERENCES Reserva (id_reserva),
    CONSTRAINT FK_Pago_MetodoPago FOREIGN KEY (id_metodo_pago) REFERENCES MetodoPago (id_metodo_pago),
    CONSTRAINT UQ_Pago_reserva UNIQUE (id_reserva),            -- una reserva tiene como máximo un pago
    CONSTRAINT CK_Pago_monto CHECK (monto > 0),
    CONSTRAINT CK_Pago_comision_monto CHECK (comision >= 0 AND comision <= monto),
    CONSTRAINT CK_Pago_estado CHECK (estado IN ('Pendiente', 'Pagado', 'Reembolsado'))
);

CREATE TABLE Calificacion (
    id_calificacion INT IDENTITY(1,1) NOT NULL,
    id_reserva      INT          NOT NULL,
    autor           VARCHAR(6)   NOT NULL,
    puntuacion      TINYINT      NOT NULL,
    comentario      VARCHAR(400) NULL,
    fecha           DATETIME2(0) NOT NULL CONSTRAINT DF_Calificacion_fecha DEFAULT (SYSDATETIME()),
    visible         BIT          NOT NULL CONSTRAINT DF_Calificacion_visible DEFAULT (1),
    CONSTRAINT PK_Calificacion PRIMARY KEY (id_calificacion),
    CONSTRAINT FK_Calificacion_Reserva FOREIGN KEY (id_reserva) REFERENCES Reserva (id_reserva),
    CONSTRAINT UQ_Calificacion UNIQUE (id_reserva, autor),     -- una del alumno y una del tutor por reserva
    CONSTRAINT CK_Calificacion_autor CHECK (autor IN ('Alumno', 'Tutor')),
    CONSTRAINT CK_Calificacion_puntuacion CHECK (puntuacion BETWEEN 1 AND 5)
);

CREATE TABLE Material (
    id_material  INT IDENTITY(1,1) NOT NULL,
    id_sesion    INT          NOT NULL,
    titulo       VARCHAR(120) NOT NULL,
    tipo         VARCHAR(12)  NOT NULL,
    url          VARCHAR(250) NOT NULL,
    fecha_subida DATETIME2(0) NOT NULL CONSTRAINT DF_Material_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Material PRIMARY KEY (id_material),
    CONSTRAINT FK_Material_Sesion FOREIGN KEY (id_sesion) REFERENCES Sesion (id_sesion),
    CONSTRAINT CK_Material_tipo CHECK (tipo IN ('PDF', 'Enlace', 'Presentación', 'Video', 'Ejercicios')),
    CONSTRAINT CK_Material_url CHECK (url LIKE 'http%')
);
GO

/* ============================================================
   5. Índices para las claves foráneas más consultadas
   ============================================================ */
CREATE INDEX IX_Carrera_universidad ON Carrera (id_universidad);
CREATE INDEX IX_Curso_carrera       ON Curso (id_carrera);
CREATE INDEX IX_Alumno_carrera      ON Alumno (id_carrera);
CREATE INDEX IX_TutorCurso_curso    ON TutorCurso (id_curso);
CREATE INDEX IX_Sesion_tutor_curso  ON Sesion (id_tutor_curso, fecha);
CREATE INDEX IX_Reserva_alumno      ON Reserva (id_alumno);
CREATE INDEX IX_Material_sesion     ON Material (id_sesion);
GO

PRINT 'Base de datos TutorUP creada: 14 tablas.';
GO
GO

/* ===================== PARTE 2: 02_carga_tutorup.sql ===================== */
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
GO

/* ===================== PARTE 3: 03_verificacion_tutorup.sql ===================== */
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
GO

/* ===================== PARTE 4: 04_consultas_tutorup.sql ===================== */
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
GO
