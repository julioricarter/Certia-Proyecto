import { SNSClient, PublishCommand } from "@aws-sdk/client-sns";
import { SESv2Client, SendEmailCommand } from "@aws-sdk/client-sesv2";
import { elegirCanal, construirSms, construirCorreo, leerEvento } from "./mensajes.mjs";

const sns = new SNSClient({});
const ses = new SESv2Client({});
const REMITENTE = process.env.REMITENTE_CORREO;

// Procesa un lote de SQS. Los mensajes que fallan vuelven a la cola y, tras
// 3 intentos, pasan a la DLQ (RNF-06); los demás no se repiten.
export async function handler(evento) {
  const fallidos = [];

  for (const registro of evento.Records ?? []) {
    try {
      const aviso = leerEvento(registro);
      if (elegirCanal(aviso) === "sms") {
        await sns.send(new PublishCommand(construirSms(aviso)));
      } else {
        await ses.send(new SendEmailCommand(construirCorreo(aviso, REMITENTE)));
      }
    } catch (error) {
      console.error(JSON.stringify({ mensaje: "no se pudo notificar", id: registro.messageId, error: error.message }));
      fallidos.push({ itemIdentifier: registro.messageId });
    }
  }

  return { batchItemFailures: fallidos };
}