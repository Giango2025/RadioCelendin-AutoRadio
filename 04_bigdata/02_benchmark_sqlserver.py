import sys
import time
import csv
from pathlib import Path
import pyodbc

server = sys.argv[1] if len(sys.argv) > 1 else "localhost"

cs = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    f"SERVER={server};"
    "DATABASE=RadioCelendinAutoRadio_EF_DW;"
    "Trusted_Connection=yes;"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
)

sql = """
WITH x AS (
    SELECT TOP (?)
        e.Emitidos,
        c.CodigoCampana
    FROM dbo.FactEmision e
    INNER JOIN dbo.DimCampana c
        ON c.CampanaKey = e.CampanaKey
    ORDER BY e.EmisionKey
)
SELECT
    CodigoCampana,
    SUM(Emitidos) AS emitidos,
    COUNT(*) AS cantidad
FROM x
GROUP BY CodigoCampana
"""

records = []

with pyodbc.connect(cs) as cn:
    cur = cn.cursor()

    print("Conexion SQL Server: CORRECTA")
    print("Base de datos: RadioCelendinAutoRadio_EF_DW")
    print("-" * 55)

    for n in (100, 500, 960):
        t0 = time.perf_counter()

        cur.execute(sql, n)
        rows = cur.fetchall()

        elapsed = time.perf_counter() - t0
        segundos = round(elapsed, 6)
        programados = sum(r[2] for r in rows)
        emitidos = sum(r[1] for r in rows)

        records.append([
            n, segundos, len(rows),
            programados, emitidos
        ])

        print(
            f"Filas: {n} | "
            f"Tiempo SQL: {segundos:.6f} s | "
            f"Campanas: {len(rows)} | "
            f"Programados: {programados} | "
            f"Emitidos: {emitidos}"
        )

archivo = Path(__file__).parent / "tiempos_sqlserver.csv"

with archivo.open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow([
        "filas", "segundos", "campanas",
        "programados", "emitidos"
    ])
    w.writerows(records)

print("-" * 55)
print("BENCHMARK SQL SERVER FINALIZADO")
print("Archivo generado:", archivo)