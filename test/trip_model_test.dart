import 'package:flutter_test/flutter_test.dart';

import 'package:alforja/models/compra_model.dart';
import 'package:alforja/models/trip_model.dart';

TripModel makeTrip() {
  return TripModel(
    tripID: 1,
    tripName: 'Test',
    activo: 1,
    nombrePais: 'Cuba',
    fechaInicioViaje: '2026-01-01',
    coin1Price: 100.0,
    coin2Price: 50.0,
    gastoCompras: 0.0,
    otrosGastos: 0.0,
    gananciaComprasReal: 0.0,
    gananciaComprasXKilo: 0.0,
    gastoComprasXKilo: 0.0,
    kilosTotales: 0.0,
    rentabilidad: 0.0,
    rentabilidadXKilo: 0.0,
    rentabilidadPorcentual: 0.0,
  );
}

CompraModel makeCompra() {
  return CompraModel(
    tripID: 1,
    id: 1,
    compraNombre: 'Item',
    cantU: 2,
    pesoT: 4.0,
    compraPrecio: 100.0,
    ventaCUPXUnidad: 50.0,
  );
}

void main() {
  test('addCompra updates gasto, ganancia, kilos and rentabilidad', () {
    final t = makeTrip();
    t.addCompra(makeCompra());

    // gastoCompras = 0 + 100/50 = 2
    expect(t.gastoCompras, 2.0);
    // gananciaComprasReal = 0 + (2*50)/100 = 1
    expect(t.gananciaComprasReal, 1.0);
    // kilosTotales = 0 + 4 = 4
    expect(t.kilosTotales, 4.0);
    // gastoComprasXKilo = 2/4 = 0.5
    expect(t.gastoComprasXKilo, 0.5);
    // gananciaComprasXKilo = 1/4 = 0.25
    expect(t.gananciaComprasXKilo, 0.25);
    // _actualizarRentabilidad: gastoTotal = 2+0 = 2; rentabilidad = 1-2 = -1
    expect(t.rentabilidad, -1.0);
    // rentabilidadPorcentual = (1-2)*100/2 = -50
    expect(t.rentabilidadPorcentual, -50.0);
  });

  test('addGasto accumulates otrosGastos and recomputes rentabilidad', () {
    final t = makeTrip();
    t.addGasto(30.0);

    expect(t.otrosGastos, 30.0);
    // gastoTotal = 0 + 30 = 30; rentabilidad = 0 - 30 = -30
    expect(t.rentabilidad, -30.0);
    // rentabilidadPorcentual = (0-30)*100/30 = -100
    expect(t.rentabilidadPorcentual, -100.0);
  });

  test('deleteGasto reverses addGasto', () {
    final t = makeTrip();
    t.addGasto(30.0);
    t.deleteGasto(30.0);

    expect(t.otrosGastos, 0.0);
    // gastoTotal = 0; rentabilidad = 0 - 0 = 0
    expect(t.rentabilidad, 0.0);
  });

  test('setCoin1Price updates price and recomputes profitability', () {
    final t = makeTrip();
    t.setCoin1Price(200.0);

    expect(t.coin1Price, 200.0);
    // gananciaComprasReal = 0 * 100 / 200 = 0
    expect(t.gananciaComprasReal, 0.0);
  });

  test('setCoin2Price updates price and recomputes profitability', () {
    final t = makeTrip();
    t.setCoin2Price(100.0);

    expect(t.coin2Price, 100.0);
    // gastoCompras = 0 * 50 / 100 = 0
    expect(t.gastoCompras, 0.0);
  });

  test('deleteCompra reverses addCompra', () {
    final t = makeTrip();
    final c = makeCompra();
    t.addCompra(c);
    t.deleteCompra(c);

    expect(t.gastoCompras, 0.0);
    expect(t.gananciaComprasReal, 0.0);
    expect(t.kilosTotales, 0.0);
  });

  test('deleteCompra of last purchase leaves kilosTotales at zero (edge)', () {
    final t = makeTrip();
    final c = makeCompra(); // pesoT = 4.0
    t.addCompra(c);
    expect(t.kilosTotales, 4.0);

    t.deleteCompra(c);
    expect(t.kilosTotales, 0.0);
    // Dart double division by zero yields Infinity, not an exception;
    // the force-unwraps (`coin1Price!`, `kilosTotales!`) are the real risk.
  });

  test('setCoin1Price is a no-op when coin1Price is null (no crash)', () {
    final t = TripModel(
      tripID: 1,
      tripName: 'Test',
      activo: 1,
      nombrePais: 'Cuba',
      fechaInicioViaje: '2026-01-01',
      coin1Price: null,
      coin2Price: 50.0,
      gastoCompras: 0.0,
      otrosGastos: 0.0,
      gananciaComprasReal: 0.0,
      gananciaComprasXKilo: 0.0,
      gastoComprasXKilo: 0.0,
      kilosTotales: 4.0,
      rentabilidad: 0.0,
      rentabilidadXKilo: 0.0,
      rentabilidadPorcentual: 0.0,
    );

    // Should not throw; it's a safe no-op when coin1Price is null.
    expect(() => t.setCoin1Price(50.0), returnsNormally);
    expect(t.coin1Price, isNull);
  });
}
