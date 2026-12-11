import { test } from "node:test";
import assert from "node:assert/strict";
import { construirRegistro, rutaDelEvento, DURACION_CONEXION_SEGUNDOS } from "../src/conexion.mjs";

const evento = {
  requestContext: { connectionId: "abc123", routeKey: "$connect" },
  queryStringParameters: { hogar_id: "h-1" },
};

test("arma el registro con TTL de 2 horas", () => {
  const registro = construirRegistro(evento, 1_000_000_000);
  assert.equal(registro.connection_id.S, "abc123");
  assert.equal(registro.hogar_id.S, "h-1");
  assert.equal(Number(registro.expira_en.N) - Number(registro.conectado_en.N), DURACION_CONEXION_SEGUNDOS);
});

test("rechaza una conexión sin hogar_id", () => {
  assert.throws(() => construirRegistro({ requestContext: { connectionId: "x" } }), /hogar_id/);
});

test("reconoce la ruta del WebSocket", () => {
  assert.equal(rutaDelEvento(evento), "$connect");
  assert.equal(rutaDelEvento({}), "$default");
});