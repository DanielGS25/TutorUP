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
