// =========================================================
// TutorUP - Base de datos no relacional (MongoDB 7)
// Creación de colecciones con JSON Schema Validation y carga de datos.
// Versión 2.0: los documentos referencian a los alumnos, tutores,
// administradores y reservas de la carga de SQL Server (modelo de 14 tablas).
// Ejecutar con: mongosh 05_creacion_carga_tutorup_mongodb.js
// =========================================================
db = db.getSiblingDB("tutorup");
db.dropDatabase();

// ---------- Colección 1: validaciones_tutor (patrón de documento embebido) ----------
db.createCollection("validaciones_tutor", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "Solicitud de validación de un tutor",
      required: ["id_tutor", "tutor", "estado", "fecha_solicitud", "documentos"],
      additionalProperties: false,
      properties: {
        _id: { bsonType: "objectId" },
        id_tutor: { bsonType: "int", minimum: 1, description: "Referencia a Tutor.id_tutor en SQL Server" },
        tutor: {
          bsonType: "object",
          required: ["nombres", "apellidos", "tipo_tutor"],
          properties: {
            nombres: { bsonType: "string", minLength: 2, maxLength: 60 },
            apellidos: { bsonType: "string", minLength: 2, maxLength: 60 },
            tipo_tutor: { enum: ["Alumno destacado", "Profesional"] }
          }
        },
        estado: { enum: ["Pendiente", "Aprobado", "Rechazado"] },
        fecha_solicitud: { bsonType: "date" },
        cursos_postulados: { bsonType: "array", minItems: 1, uniqueItems: true, items: { bsonType: "string" } },
        documentos: {
          bsonType: "array", minItems: 1, maxItems: 10,
          items: {
            bsonType: "object",
            required: ["tipo", "nombre_archivo", "url", "fecha_subida", "estado"],
            properties: {
              tipo: { enum: ["DNI", "CV", "Constancia de notas", "Certificado", "Título profesional"] },
              nombre_archivo: { bsonType: "string", pattern: "^.+\\.(pdf|jpg|png)$" },
              url: { bsonType: "string", pattern: "^https://" },
              fecha_subida: { bsonType: "date" },
              estado: { enum: ["Pendiente", "Aceptado", "Observado"] },
              observacion: { bsonType: "string", maxLength: 300 }
            }
          }
        },
        revisiones: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["id_administrador", "fecha", "resultado"],
            properties: {
              id_administrador: { bsonType: "int", minimum: 1 },
              fecha: { bsonType: "date" },
              resultado: { enum: ["Aprobado", "Rechazado", "Observado"] },
              comentario: { bsonType: "string", maxLength: 300 }
            }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});
db.validaciones_tutor.createIndex({ id_tutor: 1 }, { unique: true });
db.validaciones_tutor.createIndex({ estado: 1, fecha_solicitud: 1 });

// ---------- Colección 2: conversaciones (patrón subset: guarda solo los últimos 5 mensajes) ----------
const mensajeSchema = {
  bsonType: "object",
  required: ["emisor", "texto", "fecha", "leido"],
  properties: {
    emisor: { enum: ["Alumno", "Tutor"] },
    texto: { bsonType: "string", minLength: 1, maxLength: 1000 },
    fecha: { bsonType: "date" },
    leido: { bsonType: "bool" },
    adjunto: {
      bsonType: "object",
      required: ["nombre", "tipo", "url"],
      properties: {
        nombre: { bsonType: "string" },
        tipo: { enum: ["PDF", "Imagen", "Enlace"] },
        url: { bsonType: "string", pattern: "^https://" }
      }
    }
  }
};
db.createCollection("conversaciones", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "Conversación entre un alumno y un tutor",
      required: ["id_alumno", "id_tutor", "alumno", "tutor", "curso", "fecha_inicio", "ultima_actividad", "total_mensajes", "no_leidos", "ultimos_mensajes"],
      properties: {
        _id: { bsonType: "string", pattern: "^c[0-9]{3,}$" },
        id_alumno: { bsonType: "int", minimum: 1, description: "Referencia a Alumno.id_alumno" },
        id_tutor: { bsonType: "int", minimum: 1, description: "Referencia a Tutor.id_tutor" },
        id_reserva: { bsonType: "int", minimum: 1 },
        alumno: { bsonType: "object", required: ["nombre"], properties: { nombre: { bsonType: "string" } } },
        tutor: { bsonType: "object", required: ["nombre"], properties: { nombre: { bsonType: "string" } } },
        curso: { bsonType: "string" },
        fecha_inicio: { bsonType: "date" },
        ultima_actividad: { bsonType: "date" },
        total_mensajes: { bsonType: "int", minimum: 0 },
        no_leidos: {
          bsonType: "object", required: ["alumno", "tutor"],
          properties: { alumno: { bsonType: "int", minimum: 0 }, tutor: { bsonType: "int", minimum: 0 } }
        },
        ultimos_mensajes: { bsonType: "array", maxItems: 5, items: mensajeSchema }
      }
    }
  }
});
db.conversaciones.createIndex({ id_tutor: 1, ultima_actividad: -1 });
db.conversaciones.createIndex({ id_alumno: 1, ultima_actividad: -1 });

// ---------- Colección 3: mensajes (historial completo de cada conversación) ----------
db.createCollection("mensajes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "Mensaje del chat",
      required: ["id_conversacion", "emisor", "texto", "fecha", "leido"],
      properties: Object.assign({ _id: { bsonType: "objectId" }, id_conversacion: { bsonType: "string" } }, mensajeSchema.properties)
    }
  }
});
db.mensajes.createIndex({ id_conversacion: 1, fecha: 1 });
db.mensajes.createIndex({ texto: "text" }, { default_language: "spanish" });

// ---------- Carga de datos ----------
// 8 solicitudes de validación (una por tutor de la tabla Tutor)
db.validaciones_tutor.insertMany([
  {
    id_tutor: 1,
    tutor: { nombres: "Ricardo", apellidos: "Palacios Gómez", tipo_tutor: "Profesional" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-01T15:00:00Z"),
    cursos_postulados: ["Cálculo I", "Física I", "Estática", "Cálculo Diferencial"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_1.pdf", url: "https://files.tutorup.pe/validaciones/1/dni.pdf", fecha_subida: ISODate("2026-08-01T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_1.pdf", url: "https://files.tutorup.pe/validaciones/1/cv.pdf", fecha_subida: ISODate("2026-08-01T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Título profesional", nombre_archivo: "titulo_1.pdf", url: "https://files.tutorup.pe/validaciones/1/titulo.pdf", fecha_subida: ISODate("2026-08-01T15:10:00Z"), estado: "Aceptado" },
      { tipo: "Certificado", nombre_archivo: "certificado_1.jpg", url: "https://files.tutorup.pe/validaciones/1/certificado.jpg", fecha_subida: ISODate("2026-08-01T15:15:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 1, fecha: ISODate("2026-08-05T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 2,
    tutor: { nombres: "Natalia", apellidos: "Vílchez Ortiz", tipo_tutor: "Alumno destacado" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-02T15:00:00Z"),
    cursos_postulados: ["Matemática Discreta", "Base de Datos", "Programación Orientada a Objetos"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_2.pdf", url: "https://files.tutorup.pe/validaciones/2/dni.pdf", fecha_subida: ISODate("2026-08-02T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_2.pdf", url: "https://files.tutorup.pe/validaciones/2/cv.pdf", fecha_subida: ISODate("2026-08-02T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Constancia de notas", nombre_archivo: "constancia_notas_2.pdf", url: "https://files.tutorup.pe/validaciones/2/constancia_notas.pdf", fecha_subida: ISODate("2026-08-06T00:30:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 1, fecha: ISODate("2026-08-04T16:00:00Z"), resultado: "Observado", comentario: "La constancia de notas no muestra el ciclo 2026-1; se pidió volver a subirla." },
      { id_administrador: 1, fecha: ISODate("2026-08-06T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 3,
    tutor: { nombres: "Martín", apellidos: "Cueva Rosales", tipo_tutor: "Profesional" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-04T15:00:00Z"),
    cursos_postulados: ["Contabilidad Financiera", "Estadística para los Negocios"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_3.pdf", url: "https://files.tutorup.pe/validaciones/3/dni.pdf", fecha_subida: ISODate("2026-08-04T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_3.pdf", url: "https://files.tutorup.pe/validaciones/3/cv.pdf", fecha_subida: ISODate("2026-08-04T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Título profesional", nombre_archivo: "titulo_3.pdf", url: "https://files.tutorup.pe/validaciones/3/titulo.pdf", fecha_subida: ISODate("2026-08-04T15:10:00Z"), estado: "Aceptado" },
      { tipo: "Certificado", nombre_archivo: "certificado_3.jpg", url: "https://files.tutorup.pe/validaciones/3/certificado.jpg", fecha_subida: ISODate("2026-08-04T15:15:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 2, fecha: ISODate("2026-08-10T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 4,
    tutor: { nombres: "Paola", apellidos: "Benites Arce", tipo_tutor: "Alumno destacado" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-08T15:00:00Z"),
    cursos_postulados: ["Derecho Civil I"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_4.pdf", url: "https://files.tutorup.pe/validaciones/4/dni.pdf", fecha_subida: ISODate("2026-08-08T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_4.pdf", url: "https://files.tutorup.pe/validaciones/4/cv.pdf", fecha_subida: ISODate("2026-08-08T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Constancia de notas", nombre_archivo: "constancia_notas_4.pdf", url: "https://files.tutorup.pe/validaciones/4/constancia_notas.pdf", fecha_subida: ISODate("2026-08-08T15:10:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 2, fecha: ISODate("2026-08-12T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 5,
    tutor: { nombres: "Luis", apellidos: "Huanca Ticona", tipo_tutor: "Alumno destacado" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-15T15:00:00Z"),
    cursos_postulados: ["Cálculo Diferencial", "Estadística Inferencial"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_5.pdf", url: "https://files.tutorup.pe/validaciones/5/dni.pdf", fecha_subida: ISODate("2026-08-15T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_5.pdf", url: "https://files.tutorup.pe/validaciones/5/cv.pdf", fecha_subida: ISODate("2026-08-15T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Constancia de notas", nombre_archivo: "constancia_notas_5.pdf", url: "https://files.tutorup.pe/validaciones/5/constancia_notas.pdf", fecha_subida: ISODate("2026-08-19T00:30:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 1, fecha: ISODate("2026-08-17T16:00:00Z"), resultado: "Observado", comentario: "Falta la constancia de pertenecer al tercio superior." },
      { id_administrador: 1, fecha: ISODate("2026-08-20T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 6,
    tutor: { nombres: "Elena", apellidos: "Sánchez Puente", tipo_tutor: "Profesional" },
    estado: "Aprobado",
    fecha_solicitud: ISODate("2026-08-18T15:00:00Z"),
    cursos_postulados: ["Estadística Aplicada a la Psicología", "Estadística para los Negocios"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_6.pdf", url: "https://files.tutorup.pe/validaciones/6/dni.pdf", fecha_subida: ISODate("2026-08-18T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_6.pdf", url: "https://files.tutorup.pe/validaciones/6/cv.pdf", fecha_subida: ISODate("2026-08-18T15:05:00Z"), estado: "Aceptado" },
      { tipo: "Título profesional", nombre_archivo: "titulo_6.pdf", url: "https://files.tutorup.pe/validaciones/6/titulo.pdf", fecha_subida: ISODate("2026-08-18T15:10:00Z"), estado: "Aceptado" },
      { tipo: "Certificado", nombre_archivo: "certificado_6.jpg", url: "https://files.tutorup.pe/validaciones/6/certificado.jpg", fecha_subida: ISODate("2026-08-18T15:15:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 2, fecha: ISODate("2026-08-22T21:00:00Z"), resultado: "Aprobado", comentario: "Documentos completos y verificados." }
    ]
  },
  {
    id_tutor: 7,
    tutor: { nombres: "Kevin", apellidos: "Lozano Prado", tipo_tutor: "Alumno destacado" },
    estado: "Pendiente",
    fecha_solicitud: ISODate("2026-11-20T15:00:00Z"),
    cursos_postulados: ["Estática"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_7.pdf", url: "https://files.tutorup.pe/validaciones/7/dni.pdf", fecha_subida: ISODate("2026-11-20T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_7.pdf", url: "https://files.tutorup.pe/validaciones/7/cv.pdf", fecha_subida: ISODate("2026-11-20T15:05:00Z"), estado: "Pendiente" },
      { tipo: "Constancia de notas", nombre_archivo: "constancia_notas_7.pdf", url: "https://files.tutorup.pe/validaciones/7/constancia_notas.pdf", fecha_subida: ISODate("2026-11-20T15:10:00Z"), estado: "Observado", observacion: "El archivo está borroso y no se leen las notas; debe subirlo de nuevo." }
    ],
    revisiones: [
      { id_administrador: 2, fecha: ISODate("2026-11-22T16:00:00Z"), resultado: "Observado", comentario: "La constancia de notas es ilegible. El tutor debe volver a subirla." }
    ]
  },
  {
    id_tutor: 8,
    tutor: { nombres: "Rodrigo", apellidos: "Aguirre Bravo", tipo_tutor: "Alumno destacado" },
    estado: "Rechazado",
    fecha_solicitud: ISODate("2026-08-30T15:00:00Z"),
    cursos_postulados: ["Cálculo I", "Física I"],
    documentos: [
      { tipo: "DNI", nombre_archivo: "dni_8.pdf", url: "https://files.tutorup.pe/validaciones/8/dni.pdf", fecha_subida: ISODate("2026-08-30T15:00:00Z"), estado: "Aceptado" },
      { tipo: "CV", nombre_archivo: "cv_8.pdf", url: "https://files.tutorup.pe/validaciones/8/cv.pdf", fecha_subida: ISODate("2026-08-30T15:05:00Z"), estado: "Aceptado" }
    ],
    revisiones: [
      { id_administrador: 1, fecha: ISODate("2026-09-02T21:00:00Z"), resultado: "Rechazado", comentario: "No adjuntó la constancia de notas que acredita ser alumno destacado." }
    ]
  }
]);

// 12 conversaciones entre alumnos y tutores que tienen una reserva en común
db.conversaciones.insertMany([
  {
    _id: "c001",
    id_alumno: 1,
    id_tutor: 1,
    id_reserva: 1,
    alumno: { nombre: "Lucía Fernández Ríos" },
    tutor: { nombre: "Ricardo Palacios Gómez" },
    curso: "Cálculo I",
    fecha_inicio: ISODate("2026-09-12T01:00:00Z"),
    ultima_actividad: ISODate("2026-09-15T02:00:00Z"),
    total_mensajes: 6,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Tutor", texto: "Hola, Lucía. Perfecto, envíame los ejercicios que no te salen y los revisamos.", fecha: ISODate("2026-09-12T01:30:00Z"), leido: true },
      {
        emisor: "Alumno",
        texto: "Le paso la práctica del ciclo pasado.",
        fecha: ISODate("2026-09-12T02:00:00Z"),
        leido: true,
        adjunto: { nombre: "practica_limites.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c001/practica_limites.pdf" }
      },
      { emisor: "Tutor", texto: "Recibido. Empezaremos por límites al infinito y luego continuidad.", fecha: ISODate("2026-09-12T21:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Gracias, me quedó claro el tema. ¿Puedo reservar otra sesión antes del parcial?", fecha: ISODate("2026-09-15T01:30:00Z"), leido: true },
      { emisor: "Tutor", texto: "Claro, tengo horario los miércoles en la noche.", fecha: ISODate("2026-09-15T02:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c002",
    id_alumno: 2,
    id_tutor: 2,
    id_reserva: 5,
    alumno: { nombre: "Diego Mendoza Salas" },
    tutor: { nombre: "Natalia Vílchez Ortiz" },
    curso: "Matemática Discreta",
    fecha_inicio: ISODate("2026-09-27T00:00:00Z"),
    ultima_actividad: ISODate("2026-09-29T01:00:00Z"),
    total_mensajes: 5,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Buenas noches. Tengo dudas con lógica proposicional y conjuntos.", fecha: ISODate("2026-09-27T00:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Diego. ¿Qué tema te cuesta más, las leyes lógicas o las demostraciones?", fecha: ISODate("2026-09-27T01:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Las demostraciones por contradicción.", fecha: ISODate("2026-09-27T01:12:00Z"), leido: true },
      {
        emisor: "Tutor",
        texto: "Te comparto una guía corta para que la leas antes de la sesión.",
        fecha: ISODate("2026-09-29T00:00:00Z"),
        leido: true,
        adjunto: { nombre: "guia_demostraciones.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c002/guia_demostraciones.pdf" }
      },
      { emisor: "Alumno", texto: "Gracias, la reviso hoy.", fecha: ISODate("2026-09-29T01:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c003",
    id_alumno: 1,
    id_tutor: 2,
    id_reserva: 7,
    alumno: { nombre: "Lucía Fernández Ríos" },
    tutor: { nombre: "Natalia Vílchez Ortiz" },
    curso: "Base de Datos",
    fecha_inicio: ISODate("2026-10-05T22:00:00Z"),
    ultima_actividad: ISODate("2026-10-09T02:12:00Z"),
    total_mensajes: 6,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Tutor", texto: "Sí, veremos hasta tercera forma normal con ejercicios del curso.", fecha: ISODate("2026-10-05T23:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "¿La sesión sigue en pie para hoy?", fecha: ISODate("2026-10-08T22:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Sí, a las 19:00. El enlace está en la reserva.", fecha: ISODate("2026-10-08T22:12:00Z"), leido: true },
      { emisor: "Alumno", texto: "Se me cortó la conexión, ya vuelvo a entrar.", fecha: ISODate("2026-10-09T00:18:00Z"), leido: true },
      { emisor: "Tutor", texto: "Subí la grabación al material de la sesión por si se te pasó algo.", fecha: ISODate("2026-10-09T02:12:00Z"), leido: true }
    ]
  },
  {
    _id: "c004",
    id_alumno: 4,
    id_tutor: 3,
    id_reserva: 10,
    alumno: { nombre: "Andrés Paredes Quispe" },
    tutor: { nombre: "Martín Cueva Rosales" },
    curso: "Contabilidad Financiera",
    fecha_inicio: ISODate("2026-10-09T15:00:00Z"),
    ultima_actividad: ISODate("2026-10-10T01:00:00Z"),
    total_mensajes: 4,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Buen día. ¿La sesión de Contabilidad es en la biblioteca de San Isidro?", fecha: ISODate("2026-10-09T15:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Así es, sala de estudio 2. Lleva calculadora.", fecha: ISODate("2026-10-09T16:00:00Z"), leido: true },
      {
        emisor: "Alumno",
        texto: "Le envío una foto del ejercicio de asientos que no cuadra.",
        fecha: ISODate("2026-10-09T16:30:00Z"),
        leido: true,
        adjunto: { nombre: "asiento_ejercicio3.jpg", tipo: "Imagen", url: "https://files.tutorup.pe/chat/c004/asiento_ejercicio3.jpg" }
      },
      { emisor: "Tutor", texto: "El error está en la cuenta de IGV; lo vemos el lunes con calma.", fecha: ISODate("2026-10-10T01:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c005",
    id_alumno: 6,
    id_tutor: 4,
    id_reserva: 12,
    alumno: { nombre: "Sebastián Rojas Vega" },
    tutor: { nombre: "Paola Benites Arce" },
    curso: "Derecho Civil I",
    fecha_inicio: ISODate("2026-10-11T01:00:00Z"),
    ultima_actividad: ISODate("2026-10-13T22:00:00Z"),
    total_mensajes: 4,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Hola, Paola. Necesito repasar acto jurídico para el examen.", fecha: ISODate("2026-10-11T01:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Sebastián. Prepararé casos prácticos. ¿Ya leíste el Código Civil, libro II?", fecha: ISODate("2026-10-11T02:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Solo una parte, lo termino antes de la sesión.", fecha: ISODate("2026-10-11T03:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Te dejé los casos en el material de la sesión. Avísame si tienes dudas.", fecha: ISODate("2026-10-13T22:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c006",
    id_alumno: 7,
    id_tutor: 1,
    id_reserva: 13,
    alumno: { nombre: "Mariana Gutiérrez León" },
    tutor: { nombre: "Ricardo Palacios Gómez" },
    curso: "Estática",
    fecha_inicio: ISODate("2026-10-14T19:00:00Z"),
    ultima_actividad: ISODate("2026-10-17T16:00:00Z"),
    total_mensajes: 4,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Profesor, ¿podemos ver equilibrio de cuerpos rígidos en la sesión del sábado?", fecha: ISODate("2026-10-14T19:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Sí, Mariana. Trae los problemas de la separata 4.", fecha: ISODate("2026-10-14T20:00:00Z"), leido: true },
      {
        emisor: "Alumno",
        texto: "Le comparto el enlace a la separata.",
        fecha: ISODate("2026-10-14T20:30:00Z"),
        leido: true,
        adjunto: { nombre: "separata_estatica", tipo: "Enlace", url: "https://drive.tutorup.pe/compartido/separata4-estatica" }
      },
      { emisor: "Alumno", texto: "Muchas gracias, fue muy útil.", fecha: ISODate("2026-10-17T16:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c007",
    id_alumno: 11,
    id_tutor: 5,
    id_reserva: 15,
    alumno: { nombre: "Ana Lucía Choque Mamani" },
    tutor: { nombre: "Luis Huanca Ticona" },
    curso: "Cálculo Diferencial",
    fecha_inicio: ISODate("2026-10-17T01:00:00Z"),
    ultima_actividad: ISODate("2026-10-19T23:36:00Z"),
    total_mensajes: 6,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Tutor", texto: "Hola, Ana Lucía. No te preocupes, la veremos paso a paso con ejemplos.", fecha: ISODate("2026-10-17T02:00:00Z"), leido: true },
      {
        emisor: "Tutor",
        texto: "Te mando unos ejercicios para que intentes antes de la sesión.",
        fecha: ISODate("2026-10-19T01:00:00Z"),
        leido: true,
        adjunto: { nombre: "ejercicios_cadena.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c007/ejercicios_cadena.pdf" }
      },
      { emisor: "Alumno", texto: "Listo, los intento hoy.", fecha: ISODate("2026-10-19T02:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Gracias, ya entendí. ¿Tiene sesiones en Arequipa de forma presencial?", fecha: ISODate("2026-10-19T23:06:00Z"), leido: true },
      { emisor: "Tutor", texto: "Sí, el 30 de noviembre en la biblioteca de Ingenierías de la UNSA.", fecha: ISODate("2026-10-19T23:36:00Z"), leido: true }
    ]
  },
  {
    _id: "c008",
    id_alumno: 9,
    id_tutor: 6,
    id_reserva: 17,
    alumno: { nombre: "Daniela Flores Campos" },
    tutor: { nombre: "Elena Sánchez Puente" },
    curso: "Estadística Aplicada a la Psicología",
    fecha_inicio: ISODate("2026-10-18T23:00:00Z"),
    ultima_actividad: ISODate("2026-10-19T02:00:00Z"),
    total_mensajes: 4,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Buenas noches. ¿En la sesión veremos pruebas de hipótesis para muestras pequeñas?", fecha: ISODate("2026-10-18T23:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Sí, Daniela. Veremos la t de Student con ejemplos de Psicología.", fecha: ISODate("2026-10-19T00:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Perfecto. ¿Hay que instalar algún programa?", fecha: ISODate("2026-10-19T01:00:00Z"), leido: true },
      {
        emisor: "Tutor",
        texto: "Usaremos Jamovi, es gratuito. Te paso el enlace.",
        fecha: ISODate("2026-10-19T02:00:00Z"),
        leido: true,
        adjunto: { nombre: "jamovi", tipo: "Enlace", url: "https://www.jamovi.org/download.html" }
      }
    ]
  },
  {
    _id: "c009",
    id_alumno: 2,
    id_tutor: 1,
    id_reserva: 19,
    alumno: { nombre: "Diego Mendoza Salas" },
    tutor: { nombre: "Ricardo Palacios Gómez" },
    curso: "Física I",
    fecha_inicio: ISODate("2026-10-23T22:00:00Z"),
    ultima_actividad: ISODate("2026-10-25T17:00:00Z"),
    total_mensajes: 5,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Hola, profesor. Reservé la sesión individual de Física I del lunes.", fecha: ISODate("2026-10-23T22:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Diego. Perfecto, veremos dinámica.", fecha: ISODate("2026-10-23T23:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Diego, tuve un problema de salud y no podré dictar el lunes. Ya cancelé la reserva y el pago se te reembolsa completo.", fecha: ISODate("2026-10-25T15:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "No se preocupe, profesor. ¿Podemos reprogramar la sesión para la próxima semana?", fecha: ISODate("2026-10-25T16:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Sí, apenas me recupere publico un nuevo horario y lo reprogramamos.", fecha: ISODate("2026-10-25T17:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c010",
    id_alumno: 5,
    id_tutor: 5,
    id_reserva: 20,
    alumno: { nombre: "Camila Torres Huamán" },
    tutor: { nombre: "Luis Huanca Ticona" },
    curso: "Estadística Inferencial",
    fecha_inicio: ISODate("2026-11-02T00:00:00Z"),
    ultima_actividad: ISODate("2026-11-03T07:00:00Z"),
    total_mensajes: 5,
    no_leidos: { alumno: 0, tutor: 0 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Hola. Necesito ayuda con intervalos de confianza para mi práctica.", fecha: ISODate("2026-11-02T00:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Camila. Envíame el enunciado y lo revisamos en la sesión.", fecha: ISODate("2026-11-02T01:00:00Z"), leido: true },
      {
        emisor: "Alumno",
        texto: "Aquí está.",
        fecha: ISODate("2026-11-02T02:00:00Z"),
        leido: true,
        adjunto: { nombre: "pc2_estadistica.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c010/pc2_estadistica.pdf" }
      },
      { emisor: "Alumno", texto: "¿Podemos mover la sesión media hora más tarde?", fecha: ISODate("2026-11-03T05:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "No puedo moverla porque es grupal, pero puedes conectarte cuando llegues.", fecha: ISODate("2026-11-03T07:00:00Z"), leido: true }
    ]
  },
  {
    _id: "c011",
    id_alumno: 13,
    id_tutor: 2,
    id_reserva: 6,
    alumno: { nombre: "Gabriela Soto Linares" },
    tutor: { nombre: "Natalia Vílchez Ortiz" },
    curso: "Matemática Discreta",
    fecha_inicio: ISODate("2026-09-26T23:00:00Z"),
    ultima_actividad: ISODate("2026-11-25T18:06:00Z"),
    total_mensajes: 7,
    no_leidos: { alumno: 0, tutor: 2 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Gracias por la sesión.", fecha: ISODate("2026-09-30T02:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Hola de nuevo. Reservé la sesión del 26 de noviembre sobre grafos y árboles.", fecha: ISODate("2026-11-24T20:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Gabriela. Te vi en la lista; recuerda completar el pago para confirmar tu cupo.", fecha: ISODate("2026-11-24T21:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Ya intenté pagar con Yape y me salió un error. ¿Puedo pagar con transferencia?", fecha: ISODate("2026-11-25T18:00:00Z"), leido: false },
      {
        emisor: "Alumno",
        texto: "Le envío la captura del error.",
        fecha: ISODate("2026-11-25T18:06:00Z"),
        leido: false,
        adjunto: { nombre: "error_pago.png", tipo: "Imagen", url: "https://files.tutorup.pe/chat/c011/error_pago.png" }
      }
    ]
  },
  {
    _id: "c012",
    id_alumno: 14,
    id_tutor: 5,
    id_reserva: 21,
    alumno: { nombre: "Matías Herrera Bustamante" },
    tutor: { nombre: "Luis Huanca Ticona" },
    curso: "Estadística Inferencial",
    fecha_inicio: ISODate("2026-11-02T00:00:00Z"),
    ultima_actividad: ISODate("2026-11-04T23:30:00Z"),
    total_mensajes: 5,
    no_leidos: { alumno: 0, tutor: 1 },
    ultimos_mensajes: [
      { emisor: "Alumno", texto: "Buenas tardes. Estoy en sexto ciclo y necesito reforzar estadística inferencial.", fecha: ISODate("2026-11-02T00:00:00Z"), leido: true },
      { emisor: "Tutor", texto: "Hola, Matías. ¿Qué temas entran en tu examen?", fecha: ISODate("2026-11-02T01:00:00Z"), leido: true },
      { emisor: "Alumno", texto: "Intervalos de confianza y pruebas de hipótesis para proporciones.", fecha: ISODate("2026-11-02T01:30:00Z"), leido: true },
      { emisor: "Tutor", texto: "Buen trabajo hoy. Te recomiendo practicar los ejercicios 5 a 10 de la guía.", fecha: ISODate("2026-11-04T23:18:00Z"), leido: true },
      { emisor: "Alumno", texto: "Gracias, lo haré.", fecha: ISODate("2026-11-04T23:30:00Z"), leido: false }
    ]
  }
]);

// Historial completo de mensajes (61 mensajes)
db.mensajes.insertMany([
  { id_conversacion: "c001", emisor: "Alumno", texto: "Hola, profesor. Reservé la sesión del lunes de Cálculo I. Tengo práctica de límites el miércoles.", fecha: ISODate("2026-09-12T01:00:00Z"), leido: true },
  { id_conversacion: "c001", emisor: "Tutor", texto: "Hola, Lucía. Perfecto, envíame los ejercicios que no te salen y los revisamos.", fecha: ISODate("2026-09-12T01:30:00Z"), leido: true },
  {
    id_conversacion: "c001",
    emisor: "Alumno",
    texto: "Le paso la práctica del ciclo pasado.",
    fecha: ISODate("2026-09-12T02:00:00Z"),
    leido: true,
    adjunto: { nombre: "practica_limites.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c001/practica_limites.pdf" }
  },
  { id_conversacion: "c001", emisor: "Tutor", texto: "Recibido. Empezaremos por límites al infinito y luego continuidad.", fecha: ISODate("2026-09-12T21:00:00Z"), leido: true },
  { id_conversacion: "c001", emisor: "Alumno", texto: "Gracias, me quedó claro el tema. ¿Puedo reservar otra sesión antes del parcial?", fecha: ISODate("2026-09-15T01:30:00Z"), leido: true },
  { id_conversacion: "c001", emisor: "Tutor", texto: "Claro, tengo horario los miércoles en la noche.", fecha: ISODate("2026-09-15T02:00:00Z"), leido: true },
  { id_conversacion: "c002", emisor: "Alumno", texto: "Buenas noches. Tengo dudas con lógica proposicional y conjuntos.", fecha: ISODate("2026-09-27T00:00:00Z"), leido: true },
  { id_conversacion: "c002", emisor: "Tutor", texto: "Hola, Diego. ¿Qué tema te cuesta más, las leyes lógicas o las demostraciones?", fecha: ISODate("2026-09-27T01:00:00Z"), leido: true },
  { id_conversacion: "c002", emisor: "Alumno", texto: "Las demostraciones por contradicción.", fecha: ISODate("2026-09-27T01:12:00Z"), leido: true },
  {
    id_conversacion: "c002",
    emisor: "Tutor",
    texto: "Te comparto una guía corta para que la leas antes de la sesión.",
    fecha: ISODate("2026-09-29T00:00:00Z"),
    leido: true,
    adjunto: { nombre: "guia_demostraciones.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c002/guia_demostraciones.pdf" }
  },
  { id_conversacion: "c002", emisor: "Alumno", texto: "Gracias, la reviso hoy.", fecha: ISODate("2026-09-29T01:00:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Alumno", texto: "Hola, Natalia. Reservé la sesión grupal de Base de Datos. ¿Veremos normalización?", fecha: ISODate("2026-10-05T22:00:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Tutor", texto: "Sí, veremos hasta tercera forma normal con ejercicios del curso.", fecha: ISODate("2026-10-05T23:00:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Alumno", texto: "¿La sesión sigue en pie para hoy?", fecha: ISODate("2026-10-08T22:00:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Tutor", texto: "Sí, a las 19:00. El enlace está en la reserva.", fecha: ISODate("2026-10-08T22:12:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Alumno", texto: "Se me cortó la conexión, ya vuelvo a entrar.", fecha: ISODate("2026-10-09T00:18:00Z"), leido: true },
  { id_conversacion: "c003", emisor: "Tutor", texto: "Subí la grabación al material de la sesión por si se te pasó algo.", fecha: ISODate("2026-10-09T02:12:00Z"), leido: true },
  { id_conversacion: "c004", emisor: "Alumno", texto: "Buen día. ¿La sesión de Contabilidad es en la biblioteca de San Isidro?", fecha: ISODate("2026-10-09T15:00:00Z"), leido: true },
  { id_conversacion: "c004", emisor: "Tutor", texto: "Así es, sala de estudio 2. Lleva calculadora.", fecha: ISODate("2026-10-09T16:00:00Z"), leido: true },
  {
    id_conversacion: "c004",
    emisor: "Alumno",
    texto: "Le envío una foto del ejercicio de asientos que no cuadra.",
    fecha: ISODate("2026-10-09T16:30:00Z"),
    leido: true,
    adjunto: { nombre: "asiento_ejercicio3.jpg", tipo: "Imagen", url: "https://files.tutorup.pe/chat/c004/asiento_ejercicio3.jpg" }
  },
  { id_conversacion: "c004", emisor: "Tutor", texto: "El error está en la cuenta de IGV; lo vemos el lunes con calma.", fecha: ISODate("2026-10-10T01:00:00Z"), leido: true },
  { id_conversacion: "c005", emisor: "Alumno", texto: "Hola, Paola. Necesito repasar acto jurídico para el examen.", fecha: ISODate("2026-10-11T01:00:00Z"), leido: true },
  { id_conversacion: "c005", emisor: "Tutor", texto: "Hola, Sebastián. Prepararé casos prácticos. ¿Ya leíste el Código Civil, libro II?", fecha: ISODate("2026-10-11T02:00:00Z"), leido: true },
  { id_conversacion: "c005", emisor: "Alumno", texto: "Solo una parte, lo termino antes de la sesión.", fecha: ISODate("2026-10-11T03:00:00Z"), leido: true },
  { id_conversacion: "c005", emisor: "Tutor", texto: "Te dejé los casos en el material de la sesión. Avísame si tienes dudas.", fecha: ISODate("2026-10-13T22:00:00Z"), leido: true },
  { id_conversacion: "c006", emisor: "Alumno", texto: "Profesor, ¿podemos ver equilibrio de cuerpos rígidos en la sesión del sábado?", fecha: ISODate("2026-10-14T19:00:00Z"), leido: true },
  { id_conversacion: "c006", emisor: "Tutor", texto: "Sí, Mariana. Trae los problemas de la separata 4.", fecha: ISODate("2026-10-14T20:00:00Z"), leido: true },
  {
    id_conversacion: "c006",
    emisor: "Alumno",
    texto: "Le comparto el enlace a la separata.",
    fecha: ISODate("2026-10-14T20:30:00Z"),
    leido: true,
    adjunto: { nombre: "separata_estatica", tipo: "Enlace", url: "https://drive.tutorup.pe/compartido/separata4-estatica" }
  },
  { id_conversacion: "c006", emisor: "Alumno", texto: "Muchas gracias, fue muy útil.", fecha: ISODate("2026-10-17T16:00:00Z"), leido: true },
  { id_conversacion: "c007", emisor: "Alumno", texto: "Hola, Luis. Soy de primer ciclo y me cuesta la regla de la cadena.", fecha: ISODate("2026-10-17T01:00:00Z"), leido: true },
  { id_conversacion: "c007", emisor: "Tutor", texto: "Hola, Ana Lucía. No te preocupes, la veremos paso a paso con ejemplos.", fecha: ISODate("2026-10-17T02:00:00Z"), leido: true },
  {
    id_conversacion: "c007",
    emisor: "Tutor",
    texto: "Te mando unos ejercicios para que intentes antes de la sesión.",
    fecha: ISODate("2026-10-19T01:00:00Z"),
    leido: true,
    adjunto: { nombre: "ejercicios_cadena.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c007/ejercicios_cadena.pdf" }
  },
  { id_conversacion: "c007", emisor: "Alumno", texto: "Listo, los intento hoy.", fecha: ISODate("2026-10-19T02:00:00Z"), leido: true },
  { id_conversacion: "c007", emisor: "Alumno", texto: "Gracias, ya entendí. ¿Tiene sesiones en Arequipa de forma presencial?", fecha: ISODate("2026-10-19T23:06:00Z"), leido: true },
  { id_conversacion: "c007", emisor: "Tutor", texto: "Sí, el 30 de noviembre en la biblioteca de Ingenierías de la UNSA.", fecha: ISODate("2026-10-19T23:36:00Z"), leido: true },
  { id_conversacion: "c008", emisor: "Alumno", texto: "Buenas noches. ¿En la sesión veremos pruebas de hipótesis para muestras pequeñas?", fecha: ISODate("2026-10-18T23:00:00Z"), leido: true },
  { id_conversacion: "c008", emisor: "Tutor", texto: "Sí, Daniela. Veremos la t de Student con ejemplos de Psicología.", fecha: ISODate("2026-10-19T00:00:00Z"), leido: true },
  { id_conversacion: "c008", emisor: "Alumno", texto: "Perfecto. ¿Hay que instalar algún programa?", fecha: ISODate("2026-10-19T01:00:00Z"), leido: true },
  {
    id_conversacion: "c008",
    emisor: "Tutor",
    texto: "Usaremos Jamovi, es gratuito. Te paso el enlace.",
    fecha: ISODate("2026-10-19T02:00:00Z"),
    leido: true,
    adjunto: { nombre: "jamovi", tipo: "Enlace", url: "https://www.jamovi.org/download.html" }
  },
  { id_conversacion: "c009", emisor: "Alumno", texto: "Hola, profesor. Reservé la sesión individual de Física I del lunes.", fecha: ISODate("2026-10-23T22:00:00Z"), leido: true },
  { id_conversacion: "c009", emisor: "Tutor", texto: "Hola, Diego. Perfecto, veremos dinámica.", fecha: ISODate("2026-10-23T23:00:00Z"), leido: true },
  { id_conversacion: "c009", emisor: "Tutor", texto: "Diego, tuve un problema de salud y no podré dictar el lunes. Ya cancelé la reserva y el pago se te reembolsa completo.", fecha: ISODate("2026-10-25T15:00:00Z"), leido: true },
  { id_conversacion: "c009", emisor: "Alumno", texto: "No se preocupe, profesor. ¿Podemos reprogramar la sesión para la próxima semana?", fecha: ISODate("2026-10-25T16:00:00Z"), leido: true },
  { id_conversacion: "c009", emisor: "Tutor", texto: "Sí, apenas me recupere publico un nuevo horario y lo reprogramamos.", fecha: ISODate("2026-10-25T17:00:00Z"), leido: true },
  { id_conversacion: "c010", emisor: "Alumno", texto: "Hola. Necesito ayuda con intervalos de confianza para mi práctica.", fecha: ISODate("2026-11-02T00:00:00Z"), leido: true },
  { id_conversacion: "c010", emisor: "Tutor", texto: "Hola, Camila. Envíame el enunciado y lo revisamos en la sesión.", fecha: ISODate("2026-11-02T01:00:00Z"), leido: true },
  {
    id_conversacion: "c010",
    emisor: "Alumno",
    texto: "Aquí está.",
    fecha: ISODate("2026-11-02T02:00:00Z"),
    leido: true,
    adjunto: { nombre: "pc2_estadistica.pdf", tipo: "PDF", url: "https://files.tutorup.pe/chat/c010/pc2_estadistica.pdf" }
  },
  { id_conversacion: "c010", emisor: "Alumno", texto: "¿Podemos mover la sesión media hora más tarde?", fecha: ISODate("2026-11-03T05:00:00Z"), leido: true },
  { id_conversacion: "c010", emisor: "Tutor", texto: "No puedo moverla porque es grupal, pero puedes conectarte cuando llegues.", fecha: ISODate("2026-11-03T07:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Alumno", texto: "Hola, Natalia. ¿La sesión de Matemática Discreta es solo virtual?", fecha: ISODate("2026-09-26T23:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Tutor", texto: "Sí, Gabriela, es virtual. El enlace llega con la reserva.", fecha: ISODate("2026-09-27T00:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Alumno", texto: "Gracias por la sesión.", fecha: ISODate("2026-09-30T02:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Alumno", texto: "Hola de nuevo. Reservé la sesión del 26 de noviembre sobre grafos y árboles.", fecha: ISODate("2026-11-24T20:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Tutor", texto: "Hola, Gabriela. Te vi en la lista; recuerda completar el pago para confirmar tu cupo.", fecha: ISODate("2026-11-24T21:00:00Z"), leido: true },
  { id_conversacion: "c011", emisor: "Alumno", texto: "Ya intenté pagar con Yape y me salió un error. ¿Puedo pagar con transferencia?", fecha: ISODate("2026-11-25T18:00:00Z"), leido: false },
  {
    id_conversacion: "c011",
    emisor: "Alumno",
    texto: "Le envío la captura del error.",
    fecha: ISODate("2026-11-25T18:06:00Z"),
    leido: false,
    adjunto: { nombre: "error_pago.png", tipo: "Imagen", url: "https://files.tutorup.pe/chat/c011/error_pago.png" }
  },
  { id_conversacion: "c012", emisor: "Alumno", texto: "Buenas tardes. Estoy en sexto ciclo y necesito reforzar estadística inferencial.", fecha: ISODate("2026-11-02T00:00:00Z"), leido: true },
  { id_conversacion: "c012", emisor: "Tutor", texto: "Hola, Matías. ¿Qué temas entran en tu examen?", fecha: ISODate("2026-11-02T01:00:00Z"), leido: true },
  { id_conversacion: "c012", emisor: "Alumno", texto: "Intervalos de confianza y pruebas de hipótesis para proporciones.", fecha: ISODate("2026-11-02T01:30:00Z"), leido: true },
  { id_conversacion: "c012", emisor: "Tutor", texto: "Buen trabajo hoy. Te recomiendo practicar los ejercicios 5 a 10 de la guía.", fecha: ISODate("2026-11-04T23:18:00Z"), leido: true },
  { id_conversacion: "c012", emisor: "Alumno", texto: "Gracias, lo haré.", fecha: ISODate("2026-11-04T23:30:00Z"), leido: false }
]);

print("validaciones_tutor: " + db.validaciones_tutor.countDocuments());
print("conversaciones: " + db.conversaciones.countDocuments());
print("mensajes: " + db.mensajes.countDocuments());
