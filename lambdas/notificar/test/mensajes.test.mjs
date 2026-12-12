import { test } from "node:test";
import assert from "node:assert/strict";
import { elegirCanal, construirSms, construirCorreo, leerEvento } from "../src/mensajes.mjs";

test("los avisos urgentes van por SMS y los comprobantes por correo", () => {
  assert.equal(elegirCanal({ tipo: "oferta_trabajo" }), "sms");
  assert.equal(elegirCanal({ tipo: "tecnico_llego" }), "sms");
  assert.equal(elegirCanal({ tipo: "comprobante_pago" }), "correo");
  assert.throws(() => elegirCanal({ tipo: "otro" }), /desconocido/);
});

test("arma el SMS con un teléfono peruano válido", () => {
  const sms = construirSms({ tipo: "tecnico_llego", telefono: "+51987654321", tecnico: "Luis" });
  assert.equal(sms.PhoneNumber, "+51987654321");
  assert.match(sms.Message, /Luis llegó/);
  assert.throws(() => construirSms({ tipo: "tecnico_llego", telefono: "987" }), /\+51/);
});

test("arma el correo del comprobante con el monto", () => {
  const correo = construirCorreo(
    { tipo: "comprobante_pago", correo: "hogar@ejemplo.com", servicio_id: "S-9", monto: 120 },
    "no-responder@certia.pe",
  );
  assert.deepEqual(correo.Destination.ToAddresses, ["hogar@ejemplo.com"]);
  assert.match(correo.Content.Simple.Body.Text.Data, /S\/ 120\.00/);
});

test("lee el evento que SNS dejó en la cola", () => {
  const registro = { body: JSON.stringify({ Message: JSON.stringify({ tipo: "tecnico_llego" }) }) };
  assert.equal(leerEvento(registro).tipo, "tecnico_llego");
});