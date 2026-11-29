// =========================================================
// TutorUP - Consultas para la base de datos no relacional (MongoDB 7)
// Dos consultas por integrante. Ejecutar después de 05_creacion_carga_tutorup_mongodb.js
// Ejecutar con: mongosh 06_consultas_tutorup_mongodb.js
// =========================================================
db = db.getSiblingDB("tutorup");

// ---------- Higuchi Alvarez, Victor Akio ----------

// V4. Solicitudes de validación por estado y tipo de tutor (HU17)
print("== V4");
printjson(db.validaciones_tutor.aggregate([
  { $group: { _id: { estado: "$estado", tipo: "$tutor.tipo_tutor" }, total: { $sum: 1 } } },
  { $project: { _id: 0, estado: "$_id.estado", tipo_tutor: "$_id.tipo", total: 1 } },
  { $sort: { estado: 1, total: -1 } }
]).toArray());

// V5. Bandeja de conversaciones de un tutor con mensajes sin leer (HU09)
print("== V5");
const idTutor = db.conversaciones.findOne({ "no_leidos.tutor": { $gt: 0 } }).id_tutor;
printjson(db.conversaciones.find(
  { id_tutor: idTutor },
  { _id: 1, "alumno.nombre": 1, curso: 1, "no_leidos.tutor": 1, ultima_actividad: 1,
    ultimo_mensaje: { $last: "$ultimos_mensajes.texto" } }
).sort({ ultima_actividad: -1 }).toArray());

// ---------- Carrillo Risco, Kevin Joel ----------

// K4. Documentos observados que el tutor debe volver a subir (HU11, HU17)
print("== K4");
printjson(db.validaciones_tutor.aggregate([
  { $unwind: "$documentos" },
  { $match: { "documentos.estado": "Observado" } },
  { $project: { _id: 0, id_tutor: 1,
                tutor: { $concat: ["$tutor.nombres", " ", "$tutor.apellidos"] },
                estado_solicitud: "$estado", documento: "$documentos.tipo",
                observacion: "$documentos.observacion" } },
  { $sort: { id_tutor: 1 } }
]).toArray());

// K5. Tiempo promedio de revisión de una solicitud por tipo de tutor (HU17, HU19)
print("== K5");
printjson(db.validaciones_tutor.aggregate([
  { $match: { "revisiones.0": { $exists: true } } },
  { $project: { tipo: "$tutor.tipo_tutor",
                dias: { $dateDiff: { startDate: "$fecha_solicitud",
                                     endDate: { $first: "$revisiones.fecha" }, unit: "day" } } } },
  { $group: { _id: "$tipo", solicitudes_revisadas: { $sum: 1 },
              promedio_dias: { $avg: "$dias" }, maximo_dias: { $max: "$dias" } } },
  { $project: { _id: 0, tipo_tutor: "$_id", solicitudes_revisadas: 1,
                promedio_dias: { $round: ["$promedio_dias", 1] }, maximo_dias: 1 } },
  { $sort: { tipo_tutor: 1 } }
]).toArray());

// ---------- Ramírez Huarca, Mirella Brigitte ----------

// M4. Actividad del chat por día de la semana (HU09, HU19)
print("== M4");
printjson(db.mensajes.aggregate([
  { $group: { _id: { dia: { $dayOfWeek: { date: "$fecha", timezone: "America/Lima" } },
                     emisor: "$emisor" },
              mensajes: { $sum: 1 } } },
  { $group: { _id: "$_id.dia",
              alumno: { $sum: { $cond: [{ $eq: ["$_id.emisor", "Alumno"] }, "$mensajes", 0] } },
              tutor:  { $sum: { $cond: [{ $eq: ["$_id.emisor", "Tutor"] }, "$mensajes", 0] } } } },
  { $project: { _id: 0, dia_semana: "$_id", alumno: 1, tutor: 1, total: { $add: ["$alumno", "$tutor"] } } },
  { $sort: { dia_semana: 1 } }
]).toArray());

// M5. Mensajes que hablan de reprogramar o mover una sesión (HU09)
print("== M5");
printjson(db.mensajes.find(
  { $text: { $search: "reprogramar mover" } },
  { _id: 0, id_conversacion: 1, emisor: 1, texto: 1, fecha: 1, relevancia: { $meta: "textScore" } }
).sort({ fecha: 1 }).limit(10).toArray());

// ---------- Quinto Porroa, Kaike Felix Augusto ----------

// Q4. Tipos de documento presentados y observados (HU11, HU17)
print("== Q4");
printjson(db.validaciones_tutor.aggregate([
  { $unwind: "$documentos" },
  { $group: { _id: "$documentos.tipo", presentados: { $sum: 1 },
              aceptados: { $sum: { $cond: [{ $eq: ["$documentos.estado", "Aceptado"] }, 1, 0] } },
              observados: { $sum: { $cond: [{ $eq: ["$documentos.estado", "Observado"] }, 1, 0] } } } },
  { $project: { _id: 0, tipo_documento: "$_id", presentados: 1, aceptados: 1, observados: 1 } },
  { $sort: { presentados: -1, tipo_documento: 1 } }
]).toArray());

// Q5. Conversaciones más activas con su último mensaje (HU09)
print("== Q5");
printjson(db.conversaciones.find(
  {},
  { _id: 1, "alumno.nombre": 1, "tutor.nombre": 1, curso: 1, total_mensajes: 1,
    ultimo_mensaje: { $last: "$ultimos_mensajes.texto" } }
).sort({ total_mensajes: -1, _id: 1 }).limit(5).toArray());

// ---------- Garcia Sanchez, Daniel Miguel ----------

// D4. Archivos compartidos por el chat según tipo y emisor (HU09)
print("== D4");
printjson(db.mensajes.aggregate([
  { $match: { adjunto: { $exists: true } } },
  { $group: { _id: { tipo: "$adjunto.tipo", emisor: "$emisor" }, archivos: { $sum: 1 } } },
  { $project: { _id: 0, tipo: "$_id.tipo", emisor: "$_id.emisor", archivos: 1 } },
  { $sort: { archivos: -1, tipo: 1, emisor: 1 } }
]).toArray());

// D5. Tiempo de respuesta promedio de cada tutor (HU09, HU19)
print("== D5");
printjson(db.mensajes.aggregate([
  { $setWindowFields: {
      partitionBy: "$id_conversacion", sortBy: { fecha: 1 },
      output: { anterior: { $shift: { output: { emisor: "$emisor", fecha: "$fecha" }, by: -1 } } } } },
  { $match: { emisor: "Tutor", "anterior.emisor": "Alumno" } },
  { $lookup: { from: "conversaciones", localField: "id_conversacion",
               foreignField: "_id", as: "conv" } },
  { $unwind: "$conv" },
  { $group: { _id: "$conv.tutor.nombre", respuestas: { $sum: 1 },
              minutos_promedio: { $avg: { $dateDiff: { startDate: "$anterior.fecha",
                                                        endDate: "$fecha", unit: "minute" } } } } },
  { $project: { _id: 0, tutor: "$_id", respuestas: 1,
                minutos_promedio: { $round: ["$minutos_promedio", 0] } } },
  { $sort: { minutos_promedio: 1 } }
]).toArray());
