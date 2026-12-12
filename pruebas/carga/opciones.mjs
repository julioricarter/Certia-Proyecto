// Lectura de los argumentos de la prueba de carga

// Rutas que se reparten las solicitudes: la web y los tres servicios de ECS.
export const RUTAS = ["/", "/api/solicitudes", "/api/asignacion", "/api/pagos"];

/**
 * Lee --url, --minutos, --rps y --rafaga.
 * --rafaga agrega 3 minutos a 150 solicitudes por segundo para superar el
 * límite por IP del WAF (6000 por minuto) y ver los bloqueos en las métricas.
 */
export function leerOpciones(argv) {
  const opciones = { url: "", minutos: 10, rps: 50, rafaga: false };

  for (let i = 0; i < argv.length; i++) {
    const clave = argv[i];
    if (clave === "--rafaga") opciones.rafaga = true;
    else if (clave === "--url") opciones.url = argv[++i] ?? "";
    else if (clave === "--minutos") opciones.minutos = Number(argv[++i]);
    else if (clave === "--rps") opciones.rps = Number(argv[++i]);
    else throw new Error(`Argumento desconocido: ${clave}`);
  }

  if (!/^https:\/\/[^/]+$/.test(opciones.url)) {
    throw new Error("--url debe ser https://dominio, sin barra final (por ejemplo https://certia-upao.click)");
  }
  if (!(opciones.minutos > 0 && opciones.minutos <= 60)) {
    throw new Error("--minutos debe estar entre 1 y 60");
  }
  if (!(opciones.rps > 0 && opciones.rps <= 90)) {
    throw new Error("--rps debe estar entre 1 y 90 para no activar el límite del WAF por error");
  }
  return opciones;
}

/** Fases de la prueba: tráfico normal y, si se pide, una ráfaga contra el WAF. */
export function fases(opciones) {
  const lista = [{ nombre: "trafico-normal", segundos: opciones.minutos * 60, rps: opciones.rps }];
  if (opciones.rafaga) lista.push({ nombre: "rafaga-waf", segundos: 180, rps: 150 });
  return lista;
}