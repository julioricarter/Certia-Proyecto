// Lógica pura: no llama a AWS, por eso se prueba sin credenciales.

export const DURACION_CONEXION_SEGUNDOS = 2 * 60 * 60; // 2 horas

/**
 * Arma el registro que se guarda en DynamoDB al abrir una conexión.
 * El hogar envía su identificador en la URL: wss://...?hogar_id=123
 */
export function construirRegistro(evento, ahoraMs = Date.now()) {
  const connectionId = evento?.requestContext?.connectionId;
  const hogarId = evento?.queryStringParameters?.hogar_id;

  if (!connectionId) {
    throw new Error("El evento no trae connectionId");
  }
  if (!hogarId) {
    throw new Error("Falta el parámetro hogar_id");
  }

  const ahora = Math.floor(ahoraMs / 1000);
  return {
    connection_id: { S: connectionId },
    hogar_id: { S: String(hogarId) },
    conectado_en: { N: String(ahora) },
    // DynamoDB borra el registro solo cuando vence (TTL).
    expira_en: { N: String(ahora + DURACION_CONEXION_SEGUNDOS) },
  };
}

/** Devuelve la ruta del WebSocket: $connect, $disconnect u otra. */
export function rutaDelEvento(evento) {
  return evento?.requestContext?.routeKey ?? "$default";
}