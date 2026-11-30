// Ejecutar en mongosh. Solo lectura; no modifica datos.
// Verificador nuevo, pendiente de ejecución en el laboratorio.
const lab = db.getSiblingDB('RadioCelendinAutoRadio_EF_NoSQL');
for (const nombre of ['audios','auditoria','campanas','clientes','emisiones']) {
  printjson({coleccion:nombre, existe:lab.getCollectionNames().includes(nombre), documentos:lab.getCollection(nombre).countDocuments({})});
}
const total = lab.emisiones.countDocuments({});
printjson({totalEmisiones:total, referencia:960, coincide:total===960});
printjson(lab.emisiones.getIndexes());
// El CRUD de 01_mongodb_crud.js es un ejemplo independiente en autoradio_demo.
