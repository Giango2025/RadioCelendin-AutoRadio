"""Comparación local SQL Server vs Spark sobre una misma instantánea lógica.
Solo lectura de DW; no modifica tablas ni sustituye evidencias anteriores.
Requiere Python 3.11, pyodbc, PySpark 3.5.3, Java 17 y ODBC 18.
Ejemplo: python 04_bigdata/06_benchmark_equivalente.py --server localhost\\SQLEXPRESS
"""
import argparse
import csv
import statistics
import time
from datetime import datetime, timezone
from pathlib import Path

def main():
    import pyodbc
    from pyspark.sql import SparkSession, functions as F
    from pyspark.sql.types import StructType, StructField, LongType, StringType
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--server", default="localhost")
    parser.add_argument("--repeticiones", type=int, default=5)
    args = parser.parse_args()
    if args.repeticiones < 3:
        parser.error("Se requieren al menos tres repeticiones")
    if any(c in args.server for c in ";{}"):
        parser.error("Nombre de instancia no válido")
    cs = (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={args.server};DATABASE=RadioCelendinAutoRadio_EF_DW;"
        "Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=yes;"
    )
    source = """
        SELECT e.EmisionKey, c.CodigoCampana, e.Emitidos
        FROM dbo.FactEmision e JOIN dbo.DimCampana c
        ON e.CampanaKey = c.CampanaKey ORDER BY e.EmisionKey
    """
    query = """
        WITH x AS (
            SELECT TOP (?) e.Emitidos, c.CodigoCampana
            FROM dbo.FactEmision e JOIN dbo.DimCampana c
            ON e.CampanaKey = c.CampanaKey ORDER BY e.EmisionKey
        )
        SELECT CodigoCampana, SUM(CAST(Emitidos AS bigint)), COUNT_BIG(*)
        FROM x GROUP BY CodigoCampana
    """
    def canonical(rows):
        return sorted((str(r[0]), int(r[1]), int(r[2])) for r in rows)
    def snapshot(cur):
        return [(int(r[0]), str(r[1]), int(r[2]))
                for r in cur.execute(source).fetchall()]
    spark = SparkSession.builder.master("local[2]").appName("AutoRadio-EF-equivalente").getOrCreate()
    records = []
    cn = None
    try:
        cn = pyodbc.connect(cs, autocommit=True)
        cur = cn.cursor()
        data = snapshot(cur)
        if len(data) != 960 or len({r[0] for r in data}) != 960 or sum(r[2] for r in data) != 768 or any(r[2] not in (0, 1) for r in data):
            raise RuntimeError("DW distinto del escenario de referencia 960/768; no se compara.")
        schema = StructType([StructField("id", LongType(), False),
                             StructField("campana", StringType(), False),
                             StructField("emitidos", LongType(), False)])
        for n in (100, 500, 960):
            df = spark.createDataFrame(data[:n], schema).cache()
            try:
                if df.count() != n:
                    raise RuntimeError("Cantidad inesperada en Spark")
                def sql_run():
                    return canonical(cur.execute(query, n).fetchall())
                def spark_run():
                    return canonical(df.groupBy("campana").agg(
                        F.sum("emitidos"), F.count("*")).collect())
                expected = sql_run()
                if expected != spark_run() or sum(r[2] for r in expected) != n:
                    raise RuntimeError(f"Resultados no equivalentes: {n} filas")
                times = {"SQL Server": [], "Spark": []}
                for rep in range(1, args.repeticiones + 1):
                    order = [("SQL Server", sql_run), ("Spark", spark_run)]
                    if rep % 2 == 0:
                        order.reverse()
                    for engine, run in order:
                        t = time.perf_counter()
                        result = run()
                        elapsed = time.perf_counter() - t
                        if result != expected:
                            raise RuntimeError("El resultado cambió durante la prueba")
                        times[engine].append(elapsed)
                        records.append([n, engine, rep, elapsed, len(result),
                                        sum(r[2] for r in result),
                                        sum(r[1] for r in result)])
                if snapshot(cur) != data:
                    raise RuntimeError("La fuente cambió durante la medición; repetir sin escrituras concurrentes")
                for engine, vals in times.items():
                    print(f"{n} filas | {engine}: mediana {statistics.median(vals):.6f} s | equivalencia OK")
            finally:
                df.unpersist()
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
        path = Path(__file__).resolve().parent / f"benchmark_equivalente_{stamp}.csv"
        with path.open("x", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(["filas", "motor", "repeticion", "segundos",
                             "campanas", "programados", "emitidos"])
            writer.writerows(records)
        print("Evidencia nueva:", path)
        print("Alcance: SQL incluye consulta y transferencia ODBC; Spark usa datos locales precargados.")
        print("No mide ingesta, arranque ni escalabilidad distribuida; no implica superioridad universal.")
    finally:
        if cn is not None:
            cn.close()
        spark.stop()

if __name__ == "__main__":
    main()
