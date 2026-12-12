import { createServer } from "node:http";
import { crearManejador } from "./app.mjs";

const servicio = process.env.SERVICIO ?? "solicitudes";
const puerto = Number(process.env.PUERTO ?? 8080);
const version = process.env.VERSION ?? "1.0.0";

const servidor = createServer(crearManejador(servicio, version));
servidor.listen(puerto, () => {
  console.log(JSON.stringify({ mensaje: "servicio iniciado", servicio, puerto, version }));
});

// ECS envía SIGTERM antes de detener la tarea: se terminan las solicitudes en curso.
process.on("SIGTERM", () => {
  servidor.close(() => process.exit(0));
});