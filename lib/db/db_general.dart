import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:alforja/db/countries_consults.dart';
import 'package:alforja/models/compra_model.dart';
import 'package:alforja/models/gasto_model.dart';
import 'package:alforja/models/trip_model.dart';
import 'package:alforja/db/trip_consults.dart';
import 'package:alforja/db/compras_consults.dart';
import 'package:alforja/db/gastos_consults.dart';

class DB {
  static const int _dbVersion = 3;

  /// Single source of truth for the schema (used by [_onCreate] for fresh DBs).
  /// Keep in sync with docs/DB_DESIGN.md.
  static const List<String> _createStatements = [
    '''CREATE TABLE viaje (
         id_viaje INTEGER PRIMARY KEY,
         nombre_viaje TEXT,
         activo INTEGER,
         precio_M1 DOUBLE,
         precio_M2 DOUBLE,
         nombre_pais TEXT,
         fecha_inicio_viaje TEXT,
         fecha_final_viaje TEXT)''',
    '''CREATE TABLE compra (
         id_compra INTEGER PRIMARY KEY AUTOINCREMENT,
         id_viaje INTEGER,
         nombre_compra TEXT,
         peso_total DOUBLE,
         cant_unidades INTEGER,
         compra_precio DOUBLE,
         ventaCUP DOUBLE,
         FOREIGN KEY (id_viaje) REFERENCES viaje(id_viaje) ON DELETE CASCADE)''',
    '''CREATE TABLE gasto (
         id_gasto INTEGER PRIMARY KEY AUTOINCREMENT,
         id_viaje INTEGER,
         descripcion_gasto TEXT,
         gasto_money DOUBLE,
         FOREIGN KEY (id_viaje) REFERENCES viaje(id_viaje) ON DELETE CASCADE)''',
    '''CREATE TABLE pais (
         id_pais INTEGER PRIMARY KEY,
         nombre_pais TEXT)''',
    '''CREATE TABLE activate (
         id INTEGER PRIMARY KEY CHECK (id = 1),
         act INTEGER CHECK (act IN (0, 1)))''',
    'CREATE INDEX IF NOT EXISTS idx_compra_id_viaje ON compra(id_viaje)',
    'CREATE INDEX IF NOT EXISTS idx_gasto_id_viaje ON gasto(id_viaje)',
  ];

  static Future<void> _onCreate(Database db, int version) async {
    for (final sql in _createStatements) {
      await db.execute(sql);
    }
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onUpgrade(
      Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _migrateToV2(db);
    }
    if (oldVersion < 3) {
      await _migrateToV3(db);
    }
  }

  /// v1 -> v2: adds FK constraints + AUTOINCREMENT to compra/gasto and indexes.
  /// SQLite cannot ALTER TABLE to add constraints, so tables are recreated.
  static Future<void> _migrateToV2(Database db) async {
    await db.transaction((txn) async {
      // Drop orphaned children first so FK enforcement is safe.
      await txn.execute('DELETE FROM compra WHERE id_viaje NOT IN '
          '(SELECT id_viaje FROM viaje)');
      await txn.execute('DELETE FROM gasto WHERE id_viaje NOT IN '
          '(SELECT id_viaje FROM viaje)');

      await txn.execute('''CREATE TABLE compra_new (
         id_compra INTEGER PRIMARY KEY AUTOINCREMENT,
         id_viaje INTEGER,
         nombre_compra TEXT,
         peso_total DOUBLE,
         cant_unidades INTEGER,
         compra_precio DOUBLE,
         ventaCUP DOUBLE,
         FOREIGN KEY (id_viaje) REFERENCES viaje(id_viaje) ON DELETE CASCADE)''');
      await txn.execute('INSERT INTO compra_new (id_compra, id_viaje, '
          'nombre_compra, peso_total, cant_unidades, compra_precio, ventaCUP) '
          'SELECT id_compra, id_viaje, nombre_compra, peso_total, '
          'cant_unidades, compra_precio, ventaCUP FROM compra');
      await txn.execute('DROP TABLE compra');
      await txn.execute('ALTER TABLE compra_new RENAME TO compra');

      await txn.execute('''CREATE TABLE gasto_new (
         id_gasto INTEGER PRIMARY KEY AUTOINCREMENT,
         id_viaje INTEGER,
         descripcion_gasto TEXT,
         gasto_money DOUBLE,
         FOREIGN KEY (id_viaje) REFERENCES viaje(id_viaje) ON DELETE CASCADE)''');
      await txn.execute('INSERT INTO gasto_new (id_gasto, id_viaje, '
          'descripcion_gasto, gasto_money) '
          'SELECT id_gasto, id_viaje, descripcion_gasto, gasto_money FROM gasto');
      await txn.execute('DROP TABLE gasto');
      await txn.execute('ALTER TABLE gasto_new RENAME TO gasto');

      await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_compra_id_viaje ON compra(id_viaje)');
      await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_gasto_id_viaje ON gasto(id_viaje)');
    });

    final violations = await db.rawQuery('PRAGMA foreign_key_check');
    if (violations.isNotEmpty) {
      throw StateError('Foreign key violations after migration: $violations');
    }
  }

  /// v2 -> v3: activates table gets a fixed PK (id=1) so only one row can exist.
  /// Keeps the first row's act value; removes any duplicates.
  static Future<void> _migrateToV3(Database db) async {
    await db.transaction((txn) async {
      // Keep the first act value, delete duplicates.
      await txn.execute('''CREATE TABLE activate_new (
         id INTEGER PRIMARY KEY CHECK (id = 1),
         act INTEGER CHECK (act IN (0, 1)))''');
      await txn.execute(
          'INSERT OR IGNORE INTO activate_new (id, act) SELECT 1, act FROM activate LIMIT 1');
      // If no row exists, insert default act=0.
      await txn.execute(
          'INSERT INTO activate_new (id, act) SELECT 1, 0 WHERE NOT EXISTS (SELECT 1 FROM activate_new)');
      await txn.execute('DROP TABLE activate');
      await txn.execute('ALTER TABLE activate_new RENAME TO activate');
    });
  }

  static Future<Database> _openDB() async {
    if (Platform.isAndroid) {
      return openDatabase(
        join(await getDatabasesPath(), 'tripControl.db'),
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        version: _dbVersion,
      );
    }

    var db = databaseFactoryFfi;
    String dbpath = join(await getDatabasesPath(), 'testdb.db');
    return db.openDatabase(dbpath,
        options: OpenDatabaseOptions(
          version: _dbVersion,
          onConfigure: _onConfigure,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ));
  }

  static Future<bool> isDBEmpty() async {
    Database db = await _openDB();

    List<Map<String, dynamic>> escMap = await db.query("viaje");
    if (escMap.isEmpty) {
      return true;
    } else {
      return false;
    }
  }

  static Future<void> activate(bool act) async {
    Database db = await _openDB();
    int e = act == true ? 1 : 0;
    await db.rawInsert(
        'INSERT OR REPLACE INTO activate (id, act) VALUES (1, ?)', [e]);
  }

  static Future<bool> getAct() async {
    Database db = await _openDB();

    List<Map<String, dynamic>> Q = await db.query("activate");
    if (Q.isEmpty) {
      return false;
    } else {
      return List.generate(Q.length, (i) => Q[i]['act'])[0] == 0 ? false : true;
    }
  }

//Consultas de pais
  static Future<List<String>> getCountries() async {
    Database db = await _openDB();

    return await CountriesConsults.getCountries(db);
  }

  static Future<void> insertCountries(List<String> paises) async {
    Database db = await _openDB();
    await CountriesConsults.insertCountries(db, paises);
  }

  static Future<bool> hasCountries() async {
    Database db = await _openDB();
    return await CountriesConsults.hasCountries(db);
  }
//Consultas de pais

//Consultas de viaje
  static Future<int> insertNewTrip(TripModel T) async {
    Database db = await _openDB();
    return await TripConsults.insertNewTrip(db, T);
  }

  static Future<void> updateTrip(TripModel T) async {
    Database db = await _openDB();
    TripConsults.updateTrip(db, T);
  }

  static Future<void> updatePaisTrip(int idTrip, String pais) async {
    Database db = await _openDB();
    await TripConsults.updatePaisTrip(db, idTrip, pais);
  }

  static Future<void> updateFechaInicioTrip(
      int idTrip, DateTime fechaInicio) async {
    Database db = await _openDB();
    await TripConsults.updateFechaInicioTrip(db, idTrip, fechaInicio);
  }

  static Future<void> updateFechaFinalTrip(
      int idTrip, DateTime fechaFinal) async {
    Database db = await _openDB();
    await TripConsults.updateFechaFinalTrip(db, idTrip, fechaFinal);
  }

  static Future<void> deleteTrip(int idTrip) async {
    Database db = await _openDB();
    TripConsults.deleteTrip(db, idTrip);
  }

  static Future<List<TripModel>> getTrips() async {
    Database db = await _openDB();
    return TripConsults.getTrips(db);
  }

  static Future<int> getLastIDTrip() async {
    Database db = await _openDB();
    return TripConsults.getLastIDTrip(db);
  }

  static Future<bool> verifyActiveTrip(int id) async {
    Database db = await _openDB();
    return TripConsults.verifyActiveTrip(db, id);
  }

  static Future<TripModel> getTripByID(int id) async {
    Database db = await _openDB();
    return TripConsults.getTripByID(db, id);
  }

  static Future<void> endTrip(int idTrip, String fechaFinal) async {
    Database db = await _openDB();
    TripConsults.endTrip(db, idTrip, fechaFinal);
  }

  static Future<bool> activateTrip(int idTrip) async {
    Database db = await _openDB();
    if (await TripConsults.verifyActiveTrips(db)) {
      await TripConsults.activateTrip(db, idTrip);
      return true;
    } else {
      return false;
    }
  }
  //Consultas de viaje

  //Consultas de compras
  static Future<int> insertNewCompra(CompraModel c) async {
    Database db = await _openDB();
    return await CompraConsults.insertNewCompra(db, c);
  }

  static Future<List<CompraModel>> getComprasTrip(int idTrip) async {
    Database db = await _openDB();
    return CompraConsults.getComprasTrip(db, idTrip);
  }

  static Future<void> updateCompra(CompraModel compra) async {
    Database db = await _openDB();
    CompraConsults.updateCompra(db, compra);
  }

  static Future<void> deleteCompra(int idCompra) async {
    Database db = await _openDB();
    CompraConsults.deleteCompra(db, idCompra);
  }

  static Future<int> getLastIDCompra() async {
    Database db = await _openDB();
    return CompraConsults.getLastIDCompra(db);
  }
  //Consultas de compras

  //Consultas de gastos
  static Future<int> insertNewGasto(GastoModel g) async {
    Database db = await _openDB();
    return await GastoConsults.insertNewGasto(db, g);
  }

  static Future<List<GastoModel>> getGastosTrip(int idTrip) async {
    Database db = await _openDB();
    return GastoConsults.getGastosTrip(db, idTrip);
  }

  static Future<void> updateGasto(GastoModel gasto) async {
    Database db = await _openDB();
    GastoConsults.updateGasto(db, gasto);
  }

  static Future<void> deleteGasto(int idGasto) async {
    Database db = await _openDB();
    GastoConsults.deleteGasto(db, idGasto);
  }

  static Future<int> getLastIDGasto() async {
    Database db = await _openDB();
    return GastoConsults.getLastIDGasto(db);
  }
  //Consultas de gastos
}
