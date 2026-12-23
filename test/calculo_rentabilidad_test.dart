import 'package:flutter_test/flutter_test.dart';

import 'package:alforja/utils/calculo_rentabilidad.dart';

void main() {
  test('calculoRentabilidad computes real and per-kilo profitability', () {
    // cantU=10, pesoT=5 kg, pagoM2=100, precioM1=20, cambioM1=25, cambioM2=25
    // precioTotalM1   = 200
    // precioCompraDol = 100 / 25  = 4
    // precioVentaDol  = 200 / 25  = 8
    // rentabilidadReal= 8 - 4     = 4
    final r = calculoRentabilidad(10, 5.0, 100.0, 20.0, 25.0, 25.0);

    expect(r.T, 4.0);
    // rentabilidadPorcentual = ((8-4)*100)/4 = 100
    expect(r.K.K, 100.0);
    // pesoU=0.5, cantUKg=2, costoUM2=10, costoM2Kg=20, precioM1Kg=40
    // rentabilidadKg = 40/25 - 20/25 = 1.6 - 0.8 = 0.8
    expect(r.K.T, 0.8);
  });

  test('calculoRentabilidad returns zero gain when sale equals cost', () {
    // precioVentaDolares == precioCompraDolares -> rentabilidadReal == 0
    final r = calculoRentabilidad(5, 4.0, 50.0, 10.0, 10.0, 10.0);
    // precioTotalM1=50, compra=50/10=5, venta=50/10=5, real=0
    expect(r.T, 0.0);
    expect(r.K.K, 0.0);
  });
}
