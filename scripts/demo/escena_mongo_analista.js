// =============================================================================
// escena_mongo_analista.js  ·  Demostración para el video y la defensa (se puede repetir)
// El analista de lealtad se conecta DESDE EL SERVIDOR DE APLICACIONES (anfitrión) y solo
// ve los datos personales ENMASCARADOS. Todo lo demás le es denegado. No cambia nada.
//
//   mongosh "mongodb://192.168.56.10:37017/alimentos_web?authSource=alimentos_web&directConnection=true" -u analista_lealtad --file escena_mongo_analista.js
// =============================================================================
const W = db.getSiblingDB("alimentos_web");
const intentar = (titulo, accion) => {
  try { accion(); print(`  ${titulo.padEnd(45)} -> PERMITIDO (revisar)`); }
  catch (e) { print(`  ${titulo.padEnd(45)} -> DENEGADO (${e.codeName || e.message})`); }
};

print("\n=== 1. ¿Quién soy? ===");
printjson(db.runCommand({ connectionStatus: 1 }).authInfo.authenticatedUsers);

print("\n=== 2. Lo que SÍ puedo ver: clientes ENMASCARADOS ===");
printjson(W.v_clientes_enmascarados.find({}, { _id: 0 }).limit(2).toArray());

print("\n=== 3. Lo que NO puedo hacer ===");
intentar("Leer la colección real de clientes", () => W.clientes_web.findOne());
intentar("Cambiar un precio del catálogo", () => W.catalogo_web.updateOne({ sku: "NO-EXISTE" }, { $set: { activo: true } }));
intentar("Borrar eventos de lealtad", () => W.lealtad_eventos.deleteMany({ cliente_id: "NO-EXISTE" }));
intentar("Ver los usuarios del servidor", () => db.getSiblingDB("admin").getUsers());
