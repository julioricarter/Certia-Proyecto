// Lógica pura: decide el canal y arma el mensaje de cada evento.

// Avisos que deben llegar en segundos aunque no haya internet: van por SMS.
export const EVENTOS_URGENTES = new Set(["oferta_trabajo", "tecnico_en_camino", "tecnico_llego"]);

// Avisos con detalle y formato: van por correo.
export const EVENTOS_CORREO = new Set(["comprobante_pago", "resumen_servicio"]);

/** Devuelve "sms", "correo" o lanza un error si el tipo no se reconoce. */
export function elegirCanal(evento) {
  if (EVENTOS_URGENTES.has(evento.tipo)) return "sms";
  if (EVENTOS_CORREO.has(evento.tipo)) return "correo";
  throw new Error(`Tipo de evento desconocido: ${evento.tipo}`);
}

export function construirSms(evento) {
  if (!/^\+51\d{9}$/.test(evento.telefono ?? "")) {
    throw new Error("El teléfono debe tener el formato +51 seguido de 9 dígitos");
  }
  const textos = {
    oferta_trabajo: `Certia: nuevo trabajo de ${evento.servicio} a ${evento.distancia_km} km. Acéptalo en la app.`,
    tecnico_en_camino: `Certia: ${evento.tecnico} va en camino. Llegada estimada: ${evento.minutos} min.`,
    tecnico_llego: `Certia: ${evento.tecnico} llegó a tu domicilio.`,
  };
  return { PhoneNumber: evento.telefono, Message: textos[evento.tipo] };
}

export function construirCorreo(evento, remitente) {
  if (!evento.correo) {
    throw new Error("El evento no trae correo de destino");
  }
  const asuntos = {
    comprobante_pago: `Certia: comprobante de pago del servicio ${evento.servicio_id}`,
    resumen_servicio: `Certia: resumen del servicio ${evento.servicio_id}`,
  };
  const cuerpo = [
    `Hola ${evento.nombre ?? ""}`.trim() + ",",
    "",
    `Servicio: ${evento.servicio_id}`,
    evento.monto ? `Monto pagado: S/ ${Number(evento.monto).toFixed(2)}` : null,
    "",
    "Gracias por usar Certia.",
  ]
    .filter((linea) => linea !== null)
    .join("\n");

  return {
    FromEmailAddress: remitente,
    Destination: { ToAddresses: [evento.correo] },
    Content: { Simple: { Subject: { Data: asuntos[evento.tipo] }, Body: { Text: { Data: cuerpo } } } },
  };
}

/** Extrae el evento del mensaje de SQS, que llega desde SNS. */
export function leerEvento(registroSqs) {
  const cuerpo = JSON.parse(registroSqs.body);
  return cuerpo.Message ? JSON.parse(cuerpo.Message) : cuerpo;
}