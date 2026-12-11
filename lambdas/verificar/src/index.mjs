import { DynamoDBClient, PutItemCommand } from "@aws-sdk/client-dynamodb";
import { SecretsManagerClient, GetSecretValueCommand } from "@aws-sdk/client-secrets-manager";
import { interpretarRespuesta, construirRegistro, leerSolicitud, TIEMPO_MAXIMO_MS } from "./verificacion.mjs";

const dynamo = new DynamoDBClient({});
const secretos = new SecretsManagerClient({});
const TABLA = process.env.TABLA_VERIFICACIONES;
const URL_ANTECEDENTES = process.env.URL_ANTECEDENTES;
const SECRETO_ANTECEDENTES = process.env.SECRETO_ANTECEDENTES;

let claveApi;

async function obtenerClave() {
  if (!claveApi) {
    const respuesta = await secretos.send(new GetSecretValueCommand({ SecretId: SECRETO_ANTECEDENTES }));
    claveApi = respuesta.SecretString;
  }
  return claveApi;
}

async function consultarAntecedentes(dni) {
  const respuesta = await fetch(`${URL_ANTECEDENTES}?dni=${encodeURIComponent(dni)}`, {
    headers: { Authorization: `Bearer ${await obtenerClave()}`, Accept: "application/json" },
    signal: AbortSignal.timeout(TIEMPO_MAXIMO_MS),
  });
  if (!respuesta.ok) {
    throw new Error(`El servicio de antecedentes respondió ${respuesta.status}`);
  }
  return respuesta.json();
}

// Si el servicio externo falla o tarda más de 10 s, el mensaje vuelve a la cola
// y se volveria a reintentar; mientras tanto el técnico sigue pendiente.
export async function handler(evento) {
  const fallidos = [];

  for (const registro of evento.Records ?? []) {
    try {
      const { tecnico_id: tecnicoId, dni } = leerSolicitud(registro);
      const estado = interpretarRespuesta(await consultarAntecedentes(dni));
      await dynamo.send(new PutItemCommand({ TableName: TABLA, Item: construirRegistro(tecnicoId, estado) }));
    } catch (error) {
      console.error(JSON.stringify({ mensaje: "verificación pendiente", id: registro.messageId, error: error.message }));
      fallidos.push({ itemIdentifier: registro.messageId });
    }
  }

  return { batchItemFailures: fallidos };
}