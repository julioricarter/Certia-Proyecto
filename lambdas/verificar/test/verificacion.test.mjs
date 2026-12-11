import { test } from "node:test";
import assert from "node:assert/strict";
import { interpretarRespuesta, construirRegistro, leerSolicitud } from "../src/verificacion.mjs";

test("aprueba solo sin antecedentes penales ni policiales", () => {
  assert.equal(interpretarRespuesta({ antecedentes_penales: false, antecedentes_policiales: false }), "APROBADO");
  assert.equal(interpretarRespuesta({ antecedentes_penales: true, antecedentes_policiales: false }), "RECHAZADO");
  assert.equal(interpretarRespuesta({ antecedentes_penales: false, antecedentes_policiales: true }), "RECHAZADO");
});

test("una respuesta incompleta no aprueba a nadie", () => {
  assert.throws(() => interpretarRespuesta({}), /incompleta/);
});

test("programa la próxima revisión a los 30 días", () => {
  const registro = construirRegistro("T-1", "APROBADO", Date.UTC(2026, 0, 1));
  assert.equal(registro.verificado_en.S, "2026-01-01T00:00:00.000Z");
  assert.equal(registro.proxima_revision.S, "2026-01-31T00:00:00.000Z");
});

test("exige tecnico_id y dni en la solicitud", () => {
  assert.equal(leerSolicitud({ body: JSON.stringify({ tecnico_id: "T-1", dni: "12345678" }) }).dni, "12345678");
  assert.throws(() => leerSolicitud({ body: "{}" }), /tecnico_id/);
});