import 'package:alforja/db/db_general.dart';

/// Seeds `pais` only when the table is empty.
/// `DB.hasCountries()` now returns true when countries already exist.
Future<void> initializeCountries(List<String> paises) async {
  if (!(await DB.hasCountries())) {
    await DB.insertCountries(paises);
  }
}

Future<void> setActivado(bool act) async {
  await DB.activate(act);
}

Future<bool> getActivado() async {
  return await DB.getAct();
}
