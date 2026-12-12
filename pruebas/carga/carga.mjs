// Prueba de carga de Certia: genera tráfico contra la web y la API para que
// el panel de CloudWatch muestre solicitudes, latencia, CPU y escalado.
//
// Uso (desde una PC en Perú: CloudFront solo acepta tráfico de Perú):
//   npm run carga -- --url https://certia-upao.click --minutos 10 --rps 50
//   npm run carga -- --url https://certia-upao.click --minutos 10 --rps 50 --rafaga
//
// El resultado de cada fase se guarda en resultados/ como evidencia.
import autocannon from "autocannon";
import { mkdir, writeFile } from "node:fs/promises";
import { RUTAS, leerOpciones, fases } from "./opciones.mjs";

const opciones = leerOpciones(process.argv.slice(2));
await mkdir("resultados", { recursive: true });

for (const fase of fases(opciones)) {
  console.log(`\n▶ ${fase.nombre}: ${fase.rps} solicitudes/s durante ${fase.segundos / 60} min contra ${opciones.url}`);

  const resultado = await autocannon({
    url: opciones.url,
    connections: 20,
    overallRate: fase.rps,
    duration: fase.segundos,
    // El WAF bloquea con 403 las solicitudes que no traen User-Agent.
    headers: { "user-agent": "certia-prueba-carga/1.0" },
    requests: RUTAS.map((path) => ({ method: "GET", path })),
  });

  const resumen = {
    fase: fase.nombre,
    url: opciones.url,
    inicio: resultado.start,
    fin: resultado.finish,
    solicitudes: resultado.requests.total,
    respuestas_2xx: resultado["2xx"],
    respuestas_4xx: resultado["4xx"],
    respuestas_5xx: resultado["5xx"],
    errores_de_red: resultado.errors,
    latencia_ms: { promedio: resultado.latency.average, p50: resultado.latency.p50, p99: resultado.latency.p99 },
  };

  console.table({
    solicitudes: resumen.solicitudes,
    "2xx": resumen.respuestas_2xx,
    "4xx (403 = WAF o país)": resumen.respuestas_4xx,
    "5xx": resumen.respuestas_5xx,
    "latencia p99 (ms)": resumen.latencia_ms.p99,
  });

  const archivo = `resultados/${fase.nombre}-${new Date().toISOString().replace(/[:.]/g, "-")}.json`;
  await writeFile(archivo, JSON.stringify(resumen, null, 2));
  console.log(`Resultado guardado en ${archivo}`);
}