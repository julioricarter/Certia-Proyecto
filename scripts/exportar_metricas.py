"""Exporta la evidencia de métricas y registros de un ambiente de Certia.

Se ejecuta desde el workflow exportar-metricas.yml antes del destroy, ya que el
destroy borra el panel, las alarmas y los registros de CloudWatch.

Genera en la carpeta de salida:
  graficos/*.png  
  metricas.csv    
  alarmas.csv     
  registros/*.log 
  resumen.md     
"""

import argparse
import csv
import datetime as dt
import json
import re
import unicodedata
from pathlib import Path

import boto3

MAX_EVENTOS_POR_GRUPO = 5000


def nombre_archivo(texto):
    """Convierte un título en un nombre de archivo seguro."""
    sin_tildes = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    limpio = re.sub(r"[^0-9A-Za-z]+", "-", sin_tildes).strip("-").lower()
    return limpio or "grafico"


def graficos_del_panel(cloudwatch, prefijo):
    """Lee los gráficos de métricas del panel del ambiente."""
    panel = cloudwatch.get_dashboard(DashboardName=f"{prefijo}-plataforma")
    cuerpo = json.loads(panel["DashboardBody"])
    return [w["properties"] for w in cuerpo["widgets"] if w.get("type") == "metric"]


def grafico_de_tareas(ecs, prefijo, region):
    """Arma un gráfico extra con las tareas en ejecución de cada servicio."""
    cluster = f"{prefijo}-cluster"
    servicios = []
    for pagina in ecs.get_paginator("list_services").paginate(cluster=cluster):
        servicios += [arn.split("/")[-1] for arn in pagina["serviceArns"]]
    if not servicios:
        return None
    return {
        "title": "Tareas en ejecución por servicio (escalado)",
        "region": region,
        "stat": "Average",
        "period": 60,
        "metrics": [
            ["ECS/ContainerInsights", "RunningTaskCount", "ClusterName", cluster, "ServiceName", s, {"label": s}]
            for s in sorted(servicios)
        ],
    }


def separar_metrica(entrada, stat_por_defecto, period_por_defecto):
    """Convierte una fila del panel en (Metric, Stat, Period, Label)."""
    opciones = entrada[-1] if isinstance(entrada[-1], dict) else {}
    partes = entrada[:-1] if opciones else entrada
    namespace, nombre, *dimensiones = partes
    metric = {
        "Namespace": namespace,
        "MetricName": nombre,
        "Dimensions": [{"Name": dimensiones[i], "Value": dimensiones[i + 1]} for i in range(0, len(dimensiones), 2)],
    }
    etiqueta = opciones.get("label") or " ".join([nombre] + dimensiones[1::2])
    return metric, opciones.get("stat", stat_por_defecto), opciones.get("period", period_por_defecto), etiqueta


def exportar_datos(cloudwatch, grafico, inicio, fin):
    """Devuelve las filas (gráfico, serie, fecha, valor) de un gráfico."""
    consultas, etiquetas = [], {}
    for i, entrada in enumerate(grafico["metrics"]):
        metric, stat, period, etiqueta = separar_metrica(entrada, grafico.get("stat", "Average"), grafico.get("period", 60))
        consultas.append({"Id": f"m{i}", "MetricStat": {"Metric": metric, "Period": period, "Stat": stat}, "ReturnData": True})
        etiquetas[f"m{i}"] = etiqueta

    filas = []
    paginador = cloudwatch.get_paginator("get_metric_data")
    for pagina in paginador.paginate(MetricDataQueries=consultas, StartTime=inicio, EndTime=fin, ScanBy="TimestampAscending"):
        for serie in pagina["MetricDataResults"]:
            for fecha, valor in zip(serie["Timestamps"], serie["Values"]):
                filas.append([grafico["title"], etiquetas[serie["Id"]], fecha.isoformat(), round(valor, 4)])
    return filas


def exportar_imagen(cloudwatch, grafico, horas, destino):
    """Guarda el gráfico como PNG, igual que se ve en la consola."""
    widget = dict(grafico, view="timeSeries", start=f"-PT{horas}H", end="P0D", width=1200, height=450)
    imagen = cloudwatch.get_metric_widget_image(MetricWidget=json.dumps(widget), OutputFormat="png")
    destino.write_bytes(imagen["MetricWidgetImage"])


def exportar_alarmas(cloudwatch, prefijo, inicio, fin, destino):
    """Guarda los cambios de estado de las alarmas del ambiente."""
    filas = []
    paginador = cloudwatch.get_paginator("describe_alarm_history")
    for pagina in paginador.paginate(HistoryItemType="StateUpdate", StartDate=inicio, EndDate=fin):
        for item in pagina["AlarmHistoryItems"]:
            if item["AlarmName"].startswith(prefijo):
                filas.append([item["Timestamp"].isoformat(), item["AlarmName"], item["HistorySummary"]])
    with destino.open("w", newline="", encoding="utf-8") as archivo:
        escritor = csv.writer(archivo)
        escritor.writerow(["fecha_utc", "alarma", "cambio"])
        escritor.writerows(sorted(filas))
    return len(filas)


def exportar_registros(logs, prefijo, inicio, fin, carpeta):
    """Guarda los registros de los grupos del ambiente (hasta 5000 eventos cada uno)."""
    grupos = []
    for patron in (f"/certia/{prefijo}/", f"/aws/lambda/{prefijo}-"):
        for pagina in logs.get_paginator("describe_log_groups").paginate(logGroupNamePrefix=patron):
            grupos += [g["logGroupName"] for g in pagina["logGroups"]]

    resumen = {}
    for grupo in grupos:
        lineas = []
        paginador = logs.get_paginator("filter_log_events")
        for pagina in paginador.paginate(
            logGroupName=grupo,
            startTime=int(inicio.timestamp() * 1000),
            endTime=int(fin.timestamp() * 1000),
        ):
            for evento in pagina["events"]:
                fecha = dt.datetime.fromtimestamp(evento["timestamp"] / 1000, dt.timezone.utc).isoformat()
                lineas.append(f"{fecha} {evento['message'].rstrip()}")
            if len(lineas) >= MAX_EVENTOS_POR_GRUPO:
                break
        (carpeta / f"{nombre_archivo(grupo)}.log").write_text("\n".join(lineas[:MAX_EVENTOS_POR_GRUPO]), encoding="utf-8")
        resumen[grupo] = min(len(lineas), MAX_EVENTOS_POR_GRUPO)
    return resumen


def main(argv=None, sesion=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ambiente", required=True, choices=["dev", "qa", "prod"])
    parser.add_argument("--horas", type=int, default=3)
    parser.add_argument("--salida", required=True)
    args = parser.parse_args(argv)

    sesion = sesion or boto3.session.Session()
    region = sesion.region_name
    cloudwatch, ecs, logs = sesion.client("cloudwatch"), sesion.client("ecs"), sesion.client("logs")

    prefijo = f"certia-{args.ambiente}"
    fin = dt.datetime.now(dt.timezone.utc)
    inicio = fin - dt.timedelta(hours=args.horas)

    salida = Path(args.salida)
    (salida / "graficos").mkdir(parents=True, exist_ok=True)
    (salida / "registros").mkdir(parents=True, exist_ok=True)

    graficos = graficos_del_panel(cloudwatch, prefijo)
    tareas = grafico_de_tareas(ecs, prefijo, region)
    if tareas:
        graficos.append(tareas)

    filas = []
    for n, grafico in enumerate(graficos, start=1):
        exportar_imagen(cloudwatch, grafico, args.horas, salida / "graficos" / f"{n:02d}-{nombre_archivo(grafico['title'])}.png")
        filas += exportar_datos(cloudwatch, grafico, inicio, fin)
        print(f"Gráfico {n}: {grafico['title']}")

    with (salida / "metricas.csv").open("w", newline="", encoding="utf-8") as archivo:
        escritor = csv.writer(archivo)
        escritor.writerow(["grafico", "serie", "fecha_utc", "valor"])
        escritor.writerows(filas)

    cambios = exportar_alarmas(cloudwatch, prefijo, inicio, fin, salida / "alarmas.csv")
    registros = exportar_registros(logs, prefijo, inicio, fin, salida / "registros")

    with (salida / "resumen.md").open("w", encoding="utf-8") as archivo:
        archivo.write(f"# Evidencia de métricas · {prefijo}\n\n")
        archivo.write(f"- Periodo (UTC): {inicio:%Y-%m-%d %H:%M} a {fin:%Y-%m-%d %H:%M}\n")
        archivo.write(f"- Gráficos exportados: {len(graficos)}\n")
        archivo.write(f"- Puntos de datos: {len(filas)}\n")
        archivo.write(f"- Cambios de estado de alarmas: {cambios}\n\n")
        archivo.write("| Grupo de registros | Eventos |\n|---|---|\n")
        for grupo, cantidad in sorted(registros.items()):
            archivo.write(f"| `{grupo}` | {cantidad} |\n")

    print((salida / "resumen.md").read_text(encoding="utf-8"))


if __name__ == "__main__":
    main()