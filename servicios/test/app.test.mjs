import { test } from "node:test";
import assert from "node:assert/strict";
import { crearManejador } from "../src/app.mjs";

function llamar(manejador, url) {
  const resultado = {};
  manejador(
    { url },
    {
      writeHead: (codigo) => (resultado.codigo = codigo),
      end: (cuerpo) => (resultado.cuerpo = JSON.parse(cuerpo)),
    },
  );
  return resultado;
}

test("responde /health para el ALB", () => {
  const r = llamar(crearManejador("pagos"), "/health");
  assert.equal(r.codigo, 200);
  assert.equal(r.cuerpo.estado, "ok");
  assert.equal(r.cuerpo.servicio, "pagos");
});

test("atiende solo las rutas de su servicio", () => {
  const manejador = crearManejador("solicitudes");
  assert.equal(llamar(manejador, "/api/solicitudes/123").codigo, 200);
  assert.equal(llamar(manejador, "/api/pagos").codigo, 404);
});

test("no arranca con un servicio desconocido", () => {
  assert.throws(() => crearManejador("otro"), /desconocido/);
});