// Lógica para la verificación de antecedentes.

export const TIEMPO_MAXIMO_MS = 10_000; // RNF-27: cada llamada se corta a los 10 segundos
export const DIAS_HASTA_REVISION = 30;

/**
 * Este seria aprobado solo si no hay antecedentes penales ni policiales.
 */
export function interpretarRespuesta(respuesta) {
  if (typeof respuesta?.antecedentes_penales !== "boolean" || typeof respuesta?.antecedentes_policiales !== "boolean") {
    throw new Error("Respuesta incompleta del servicio de antecedentes");
  }
  const limpio = !respuesta.antecedentes_penales && !respuesta.antecedentes_policiales;
  return limpio ? "APROBADO" : "RECHAZADO";
}

export function construirRegistro(tecnicoId, estado, ahoraMs = Date.now()) {
  const ahora = new Date(ahoraMs);
  const proxima = new Date(ahoraMs + DIAS_HASTA_REVISION * 24 * 60 * 60 * 1000);
  return {
    tecnico_id: { S: tecnicoId },
    estado: { S: estado },
    verificado_en: { S: ahora.toISOString() },
    proxima_revision: { S: proxima.toISOString() },
  };
}

export function leerSolicitud(registroSqs) {
  const cuerpo = JSON.parse(registroSqs.body);
  const solicitud = cuerpo.Message ? JSON.parse(cuerpo.Message) : cuerpo;
  if (!solicitud.tecnico_id || !solicitud.dni) {
    throw new Error("La solicitud debe traer tecnico_id y dni");
  }
  return solicitud;
}