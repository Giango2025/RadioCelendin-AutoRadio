"""Reconstruccion propuesta a partir de los CSV publicados, no restauracion BSON.
Por defecto solo valida los datos. --aplicar crea una base local NUEVA.
No elimina ni modifica una base existente. Requiere pymongo solo para aplicar.
"""
import argparse
import csv
import json
from pathlib import Path
from collections import Counter

ROOT = Path(__file__).resolve().parents[1]
DB = "RadioCelendinAutoRadio_EF_NoSQL"

def csv_rows(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))

def preparar():
    agenda = csv_rows(ROOT / "03_bi/dashboard_datos.csv")
    catalogo = csv_rows(ROOT / "00_datos/catalogo_audio.csv")
    campanas = json.loads((ROOT / "00_datos/clientes_campanas.json").read_text(encoding="utf-8-sig"))
    codigos = set()
    audios = []
    for a in catalogo:
        c = a["codigo"]
        repetido = c in codigos
        codigos.add(c)
        if (repetido or not c or len(c)>12 or
            not all(a[k].strip() for k in ("titulo","ruta","artista","genero")) or
            a["tipo"] not in ("MUSICA","ANUNCIO","CUNA") or
            a["formato"] not in ("MP3","WAV","FLAC","OGG") or
            not a["duracion_seg"].isdigit() or not 1<=int(a["duracion_seg"])<=10800):
            continue
        audios.append({**a, "duracion_seg":int(a["duracion_seg"])})
    clientes = {n: f"CLIENTE-{i}" for i,n in enumerate(sorted({c["cliente"] for c in campanas}),1)}
    mapa = {c["codigo"]: c for c in campanas}
    campanas_doc = [{"codigo":c["codigo"],"campana":f"CAMPANA-{i}",
                    "cliente":clientes[c["cliente"]],"inicio":c["inicio"],"fin":c["fin"]}
                    for i,c in enumerate(sorted(campanas,key=lambda c:c["codigo"]),1)]
    aliases = {c["codigo"]:c["campana"] for c in campanas_doc}
    emisiones = []
    for e in agenda:
        camp = mapa[e["codigo_campana"]]
        if e["cliente"] != camp["cliente"]:
            raise ValueError("Cliente inconsistente en agenda")
        doc = {**e,"cliente":clientes[camp["cliente"]],"campana":aliases[e["codigo_campana"]]}
        for k in ("prioridad","emitidos","omitidos","duracion_seg"):
            doc[k] = int(doc[k])
        doc["atraso_seg"] = int(float(e["atraso_seg"])) if e["atraso_seg"] else None
        emisiones.append(doc)
    estado = Counter(e["estado"] for e in emisiones)
    claves = {(e["bloque_ref"],e["codigo_audio"]) for e in emisiones}
    if (len(audios),len(campanas_doc),len(clientes),len(emisiones),len(claves),
        estado["EMITIDA"],estado["OMITIDA"]) != (180,12,12,960,960,768,192):
        raise ValueError("Datos distintos de la referencia EF: detener carga")
    validos = {a["codigo"] for a in audios if a["tipo"]=="ANUNCIO"}
    if any(e["codigo_audio"] not in validos or
           (e["emitidos"],e["omitidos"]) != (int(e["estado"]=="EMITIDA"),int(e["estado"]=="OMITIDA")) or
           (e["atraso_seg"] is None) != (e["estado"]=="OMITIDA") for e in emisiones):
        raise ValueError("Emisiones inconsistentes")
    tiempo = sum(e["duracion_seg"]*e["emitidos"] for e in emisiones)
    if tiempo != 29696:
        raise ValueError("Tiempo emitido diferente de referencia")
    return {"audios":audios,"campanas":campanas_doc,
            "clientes":[{"cliente":v} for v in clientes.values()],
            "emisiones":emisiones,
            "auditoria":[{"evento":"CARGA_RECONSTRUIDA","origen":"CSV sinteticos EF","total":960}]}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", choices=[DB, DB+"_Verificacion"], default=DB, help="base nueva de laboratorio o verificacion aislada")
    parser.add_argument("--aplicar", action="store_true", help="crear base local nueva")
    args = parser.parse_args()
    datos = preparar()
    print(json.dumps({k:len(v) for k,v in datos.items()},ensure_ascii=False))
    if not args.aplicar:
        print("Validacion local: no se escribio en MongoDB.")
        return
    from pymongo import MongoClient
    with MongoClient("mongodb://localhost:27017",serverSelectionTimeoutMS=5000) as client:
        client.admin.command("ping")
        if args.base in client.list_database_names():
            raise SystemExit("Base existente: no se modifica.")
        db = client[args.base]
        # Si falla una fase, queda una base parcial. No se borra automaticamente.
        for nombre, docs in datos.items():
            db.create_collection(nombre)
            db[nombre].insert_many(docs,ordered=True)
        db.audios.create_index("codigo",unique=True)
        db.campanas.create_index("codigo",unique=True)
        db.clientes.create_index("cliente",unique=True)
        db.emisiones.create_index([("bloque_ref",1),("codigo_audio",1)],unique=True)
        db.emisiones.create_index([("fecha",1),("codigo_campana",1)])
        db.emisiones.create_index("estado")
        for nombre,docs in datos.items():
            if db[nombre].count_documents({}) != len(docs):
                raise RuntimeError("Conteo incorrecto: "+nombre)
        res = list(db.emisiones.aggregate([{"$group":{"_id":None,"programados":{"$sum":1},"emitidos":{"$sum":"$emitidos"},"omitidos":{"$sum":"$omitidos"},"tiempo":{"$sum":{"$multiply":["$emitidos","$duracion_seg"]}},"atraso":{"$avg":"$atraso_seg"}}}]))[0]
        if (res["programados"],res["emitidos"],res["omitidos"],res["tiempo"],round(res["atraso"],2)) != (960,768,192,29696,36.98):
            raise RuntimeError("Indicadores MongoDB distintos de referencia")
        print(json.dumps({"base":args.base,"colecciones":{n:db[n].count_documents({}) for n in datos},"indices":{n:list(db[n].index_information()) for n in datos},"indicadores":res},ensure_ascii=False))
        print("Carga finalizada. Esquema reconstruido; no equivale a evidencia previa.")

if __name__ == "__main__":
    main()
