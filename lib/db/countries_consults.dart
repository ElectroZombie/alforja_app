import 'package:sqflite/sqflite.dart';

class CountriesConsults {
  static Future<List<String>> getCountries(Database db) async {
    List<Map<String, dynamic>> Q = await db.query("pais");
    if (Q.isEmpty) {
      return [];
    }
    return List.generate(Q.length, (i) => Q[i]['nombre_pais']);
  }

  static Future<void> insertCountries(Database db, List<String> paises) async {
    for (int i = 0; i < paises.length; i++) {
      await db.insert('pais', {'id_pais': i, 'nombre_pais': paises[i]});
    }
  }

  /// Returns true when the `pais` table already contains rows.
  static Future<bool> hasCountries(Database db) async {
    final escMap = await db.query("pais");
    return escMap.isNotEmpty;
  }
}
