import 'package:alforja/models/compra_model.dart';

class TripModel {
  int tripID;
  String tripName;
  double? coin1Price;
  double? coin2Price;
  int activo = 1;

  double gastoTotal = 0.0; //Dollar
  double? gastoCompras; //Coin2-Dollar
  double? otrosGastos; //Dollar
  double? gananciaComprasReal; //Coin1-Dollar
  double? gananciaComprasXKilo; //Coin1-Dollar
  double? gastoComprasXKilo;
  double? kilosTotales;
  double? rentabilidad; //Dollar
  double? rentabilidadXKilo;
  double? rentabilidadPorcentual;
  String? nombrePais;
  String? fechaInicioViaje;
  String? fechaFinalViaje;

  TripModel(
      {required this.tripID,
      required this.tripName,
      required this.activo,
      required this.nombrePais,
      required this.fechaInicioViaje,
      this.fechaFinalViaje,
      this.coin1Price,
      this.coin2Price,
      this.gastoCompras,
      this.otrosGastos,
      this.gananciaComprasReal,
      this.gananciaComprasXKilo,
      this.gastoComprasXKilo,
      this.kilosTotales,
      this.rentabilidad,
      this.rentabilidadXKilo,
      this.rentabilidadPorcentual});

  static TripModel nullTrip() {
    return TripModel(
        tripID: -1,
        tripName: "",
        activo: 0,
        fechaInicioViaje: "",
        nombrePais: "",
        coin1Price: 0,
        coin2Price: 0,
        fechaFinalViaje: "",
        gananciaComprasReal: 0,
        gananciaComprasXKilo: 0,
        gastoCompras: 0,
        gastoComprasXKilo: 0,
        kilosTotales: 0,
        otrosGastos: 0,
        rentabilidad: 0,
        rentabilidadPorcentual: 0,
        rentabilidadXKilo: 0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id_viaje': tripID,
      'nombre_viaje': tripName,
      'activo': activo,
      'precio_M1': coin1Price,
      'precio_M2': coin2Price,
      'nombre_pais': nombrePais,
      'fecha_inicio_viaje': fechaInicioViaje,
      'fecha_final_viaje': fechaFinalViaje
    };
  }

  void setCoin1Price(double coin) {
    if (coin1Price == null || gananciaComprasReal == null) return;

    final currentCoin1 = coin1Price!;
    final currentGanancia = gananciaComprasReal!;

    double gananciaXCoin1 = currentGanancia * currentCoin1;

    coin1Price = coin;
    gananciaComprasReal = gananciaXCoin1 / coin;

    if (kilosTotales != null && kilosTotales! > 0) {
      gananciaComprasXKilo = gananciaComprasReal! / kilosTotales!;
    }

    _actualizarRentabilidad();
  }

  void setCoin2Price(double coin) {
    if (gastoCompras == null || coin2Price == null) return;

    final currentGasto = gastoCompras!;
    final c2 = coin2Price!;

    double gastoXCoin2 = currentGasto * c2;

    coin2Price = coin;
    gastoCompras = gastoXCoin2 / coin;

    if (kilosTotales != null && kilosTotales! > 0) {
      gastoComprasXKilo = gastoCompras! / kilosTotales!;
    }

    _actualizarRentabilidad();
  }

  void _actualizarRentabilidad() {
    final gc = gastoCompras ?? 0.0;
    final og = otrosGastos ?? 0.0;
    final gcr = gananciaComprasReal ?? 0.0;

    gastoTotal = gc + og;

    rentabilidad = gcr - gastoTotal;
    rentabilidadXKilo = (gananciaComprasXKilo ?? 0.0) -
        (gastoComprasXKilo ?? 0.0);

    if (gastoTotal == 0) {
      rentabilidadPorcentual = 0;
    } else {
      rentabilidadPorcentual = (gcr - gastoTotal) * 100 / gastoTotal;
    }
  }

  void addGasto(double gasto) {
    final current = otrosGastos ?? 0.0;
    otrosGastos = current + gasto;

    _actualizarRentabilidad();
  }

  void addCompra(CompraModel compra) {
    if (coin2Price == null || coin1Price == null || kilosTotales == null) return;

    final c2 = coin2Price!;
    final c1 = coin1Price!;

    gastoCompras = (gastoCompras ?? 0.0) + compra.compraPrecio / c2;

    gananciaComprasReal = (gananciaComprasReal ?? 0.0) +
        (compra.cantU * compra.ventaCUPXUnidad) / c1;

    kilosTotales = kilosTotales! + compra.pesoT;

    if (kilosTotales! > 0) {
      gastoComprasXKilo = (gastoCompras ?? 0.0) / kilosTotales!;
      gananciaComprasXKilo = (gananciaComprasReal ?? 0.0) / kilosTotales!;
    }

    _actualizarRentabilidad();
  }

  void deleteCompra(CompraModel compra) {
    if (coin2Price == null || coin1Price == null || kilosTotales == null) return;

    final c2 = coin2Price!;
    final c1 = coin1Price!;

    gastoCompras = (gastoCompras ?? 0.0) - compra.compraPrecio / c2;

    gananciaComprasReal = (gananciaComprasReal ?? 0.0) -
        (compra.cantU * compra.ventaCUPXUnidad) / c1;

    kilosTotales = kilosTotales! - compra.pesoT;

    if (kilosTotales != null && kilosTotales! > 0) {
      gastoComprasXKilo = (gastoCompras ?? 0.0) / kilosTotales!;
      gananciaComprasXKilo = (gananciaComprasReal ?? 0.0) / kilosTotales!;
    }

    _actualizarRentabilidad();
  }

  void deleteGasto(double gasto) {
    otrosGastos = otrosGastos! - gasto;

    _actualizarRentabilidad();
  }
}
