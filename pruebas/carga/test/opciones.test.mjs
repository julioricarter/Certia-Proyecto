import { test } from "node:test";
import assert from "node:assert/strict";
import { leerOpciones, fases, RUTAS } from "../opciones.mjs";

test("lee los argumentos y aplica los valores por defecto", () => {
  const o = leerOpciones(["--url", "https://certia-upao.click"]);
  assert.deepEqual(o, { url: "https://certia-upao.click", minutos: 10, rps: 50, rafaga: false });
});

test("rechaza una URL sin https o con barra final", () => {
  assert.throws(() => leerOpciones(["--url", "http://certia-upao.click"]));
  assert.throws(() => leerOpciones(["--url", "https://certia-upao.click/"]));
});

test("no permite superar 90 solicitudes por segundo en el tráfico normal", () => {
  assert.throws(() => leerOpciones(["--url", "https://a.click", "--rps", "200"]));
});

test("la ráfaga agrega una fase que supera el límite del WAF", () => {
  const lista = fases(leerOpciones(["--url", "https://a.click", "--rafaga"]));
  assert.equal(lista.length, 2);
  assert.ok(lista[1].rps * 60 > 6000);
});

test("reparte el tráfico entre la web y los tres servicios", () => {
  assert.deepEqual(RUTAS, ["/", "/api/solicitudes", "/api/asignacion", "/api/pagos"]);
});