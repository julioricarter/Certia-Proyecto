import { DynamoDBClient, PutItemCommand, DeleteItemCommand } from "@aws-sdk/client-dynamodb";
import { construirRegistro, rutaDelEvento } from "./conexion.mjs";

const dynamo = new DynamoDBClient({});
const TABLA = process.env.TABLA_CONEXIONES;

export async function handler(evento) {
  const ruta = rutaDelEvento(evento);

  try {
    if (ruta === "$connect") {
      const item = construirRegistro(evento);
      await dynamo.send(new PutItemCommand({ TableName: TABLA, Item: item }));
      return { statusCode: 200, body: "conectado" };
    }

    if (ruta === "$disconnect") {
      const connectionId = evento.requestContext.connectionId;
      await dynamo.send(
        new DeleteItemCommand({ TableName: TABLA, Key: { connection_id: { S: connectionId } } }),
      );
      return { statusCode: 200, body: "desconectado" };
    }

    return { statusCode: 400, body: `ruta no soportada: ${ruta}` };
  } catch (error) {
    console.error(JSON.stringify({ mensaje: "error en conexiones", ruta, error: error.message }));
    return { statusCode: 400, body: error.message };
  }
}