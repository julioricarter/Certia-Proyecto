// Aplicación HTTP mínima, sin dependencias externas. La misma imagen sirve a los
// tres servicios; la variable SERVICIO indica cuál es (solicitudes, asignacion o pagos).

export const SERVICIOS = new Set(["solicitudes", "asignacion", "pagos"]);

export function crearManejador(servicio, version = "1.0.0") {
  if (!SERVICIOS.has(servicio)) {
    throw new Error(`Servicio desconocido: ${servicio}`);
  }

  return function manejar(solicitud, respuesta) {
    const ruta = new URL(solicitud.url, "http://localhost").pathname;
    const responder = (codigo, cuerpo) => {
      respuesta.writeHead(codigo, { "Content-Type": "application/json" });
      respuesta.end(JSON.stringify(cuerpo));
    };

    // El ALB revisa esta ruta cada 10 segundos (RNF-04).
    if (ruta === "/health") {
      return responder(200, { estado: "ok", servicio, version });
    }

    if (ruta === `/api/${servicio}` || ruta.startsWith(`/api/${servicio}/`)) {
      return responder(200, { servicio, version, mensaje: `Servicio de ${servicio} de Certia` });
    }

    return responder(404, { error: "ruta no encontrada" });
  };
}