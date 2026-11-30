"""Reproduce the EP fixture or generate a new deterministic synthetic batch. No private data."""
from pathlib import Path
import csv,json,random,argparse,datetime,shutil
D=Path(__file__).resolve().parent
p=argparse.ArgumentParser();p.add_argument('--nuevo',action='store_true');p.add_argument('--semilla',type=int,default=20261125);a=p.parse_args()
for f in (D/'base_ep').iterdir(): shutil.copyfile(f,D/f.name)
if a.nuevo:
 rng=random.Random(a.semilla)
 f=D/'programacion_publicitaria.csv'
 with f.open(encoding='utf-8-sig',newline='') as h: rows=list(csv.DictReader(h))
 # Preserve the clean keys, dates, first block and known error cases; vary observed synthetic emission outcomes.
 for row in rows[2:960]:
  state=rng.choices(['EMITIDA','OMITIDA','PENDIENTE'],[88,8,4])[0];row['estado']=state
  row['emision_real']=(datetime.datetime.fromisoformat(row['fecha_hora'])+datetime.timedelta(seconds=rng.randint(0,90))).isoformat(sep=' ') if state=='EMITIDA' else ''
 with f.open('w',encoding='utf-8-sig',newline='') as h:
  w=csv.DictWriter(h,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
# SQL loading is generated from the same files used by Python.
def q(v):return "N'"+str(v).replace("'","''")+"'"
lines=['USE RadioCelendinAutoRadio_EF_LAB;','GO','SET XACT_ABORT ON;',"IF EXISTS(SELECT 1 FROM dbo.Audio) THROW 52010, 'Use una base de laboratorio vacia',1;",'BEGIN TRAN;']
for c in json.loads((D/'clientes_campanas.json').read_text(encoding='utf-8-sig')):
 lines += [f"INSERT dbo.Cliente(nombre) VALUES ({q(c['cliente'])});",f"INSERT dbo.Campana(codigo,cliente_id,nombre,fecha_inicio,fecha_fin) SELECT {q(c['codigo'])},cliente_id,{q(c['nombre'])},{q(c['inicio'])},{q(c['fin'])} FROM dbo.Cliente WHERE nombre={q(c['cliente'])};"]
for name,table,cols in [('catalogo_audio.csv','StgAudio',None),('programacion_publicitaria.csv','StgAgenda',None)]:
 with (D/name).open(encoding='utf-8-sig',newline='') as h:
  for row in csv.DictReader(h): lines.append(f"INSERT dbo.{table}(lote_id,{','.join(row)}) VALUES (1,{','.join(q(v) for v in row.values())});")
lines+=['COMMIT;','GO','EXEC dbo.usp_IngestarCatalogo @LoteId=1;','EXEC dbo.usp_IngestarAgenda @LoteId=1;','GO']
(D.parent/'SQL'/'03_CARGAR_DATOS.sql').write_text('\n'.join(lines)+'\n',encoding='utf-8-sig')
print('Datos sinteticos y SQL generados; modo:', 'nuevo' if a.nuevo else 'base EP')
