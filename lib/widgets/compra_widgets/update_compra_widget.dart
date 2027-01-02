import 'package:flutter/material.dart';
import 'package:alforja/db/db_general.dart';
import 'package:alforja/models/compra_model.dart';
import 'package:alforja/models/trip_model.dart';
import 'package:alforja/widgets/object_widgets/button_widget.dart';
import 'package:alforja/widgets/object_widgets/error_dialog_widget.dart';

Widget updateCompraDialog(
    context, nombreCompra, cantU, pesoT, costoM2, ventaM1, compra, trip,
    {required bool singleton}) {
  var colors = Theme.of(context).colorScheme;
  return AlertDialog(
    backgroundColor: colors.surface,
    title: const Text('ACTUALIZAR COMPRA'),
    content: SingleChildScrollView(
        child: Column(
      children: [
        TextFormField(
          controller: nombreCompra,
          decoration: InputDecoration(
              icon: const Icon(Icons.numbers),
              fillColor: colors.surface,
              labelText: "NOMBRE DEL PRODUCTO:",
              labelStyle: const TextStyle(fontSize: 10),
              filled: true,
              constraints: BoxConstraints.loose(const Size.fromHeight(35)),
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                  borderRadius: BorderRadius.circular(10))),
        ),
        const SizedBox(
          height: 5,
        ),
        TextFormField(
          controller: cantU,
          decoration: InputDecoration(
              icon: const Icon(Icons.numbers),
              fillColor: colors.surface,
              labelText: "CANTIDAD DE UNIDADES:",
              labelStyle: const TextStyle(fontSize: 10),
              filled: true,
              constraints: BoxConstraints.loose(const Size.fromHeight(35)),
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                  borderRadius: BorderRadius.circular(10))),
        ),
        const SizedBox(
          height: 5,
        ),
        TextFormField(
          controller: pesoT,
          decoration: InputDecoration(
              icon: const Icon(Icons.numbers),
              fillColor: colors.surface,
              labelText: "PESO TOTAL (KG):",
              labelStyle: const TextStyle(fontSize: 10),
              filled: true,
              constraints: BoxConstraints.loose(const Size.fromHeight(35)),
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                  borderRadius: BorderRadius.circular(10))),
        ),
        const SizedBox(
          height: 5,
        ),
        TextFormField(
          controller: costoM2,
          decoration: InputDecoration(
              icon: const Icon(Icons.numbers),
              fillColor: colors.surface,
              labelText: "COSTO TOTAL EN MONEDA EXTRANJERA:",
              labelStyle: const TextStyle(fontSize: 10),
              filled: true,
              constraints: BoxConstraints.loose(const Size.fromHeight(35)),
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                  borderRadius: BorderRadius.circular(10))),
        ),
        const SizedBox(
          height: 5,
        ),
        TextFormField(
          controller: ventaM1,
          decoration: InputDecoration(
              icon: const Icon(Icons.numbers),
              fillColor: colors.surface,
              labelText: "PRECIO DE UNIDAD EN CUP:",
              labelStyle: const TextStyle(fontSize: 10),
              filled: true,
              constraints: BoxConstraints.loose(const Size.fromHeight(35)),
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                  borderRadius: BorderRadius.circular(10))),
        ),
      ],
    )),
    actions: [
      TextButton(
        style: dialogButtonStyleWidget(colors),
        onPressed: () {
          Navigator.pop(context); // Cerrar el diálogo sin agregar la unidad
        },
        child: const Text('CANCELAR'),
      ),
      TextButton(
        style: dialogButtonStyleWidget(colors),
        onPressed: () {
          _actualizarCompra(context, compra, nombreCompra, cantU, pesoT,
              costoM2, ventaM1, trip,
              singleton: singleton);
          Navigator.pop(
              context); // Cerrar el diálogo y pasar la unidad ingresada
        },
        child: const Text('CONFIRMAR'),
      ),
    ],
  );
}

_actualizarCompra(context, compra, nombreCompra, cantU, pesoT, costoM2, ventaM1,
    TripModel trip,
    {required bool singleton}) async {
  final cant = int.tryParse(cantU.value.text);
  final peso = double.tryParse(pesoT.value.text);
  final precio = double.tryParse(costoM2.value.text);
  final venta = double.tryParse(ventaM1.value.text);
  if (cant == null || peso == null || precio == null || venta == null) {
    errorDialogWidget("DATOS INVÁLIDOS: revise los campos numéricos", context);
    return;
  }
  CompraModel compraAct = CompraModel(
      tripID: compra.tripID,
      id: compra.id,
      compraNombre: nombreCompra.value.text,
      cantU: cant,
      pesoT: peso,
      compraPrecio: precio,
      ventaCUPXUnidad: venta);
  await DB.updateCompra(compraAct);
  if (singleton) {
    trip.deleteCompra(compra);
    trip.addCompra(compraAct);
    Navigator.pushReplacementNamed(context, '/update_trip_singleton',
        arguments: [trip, 1]);
  } else {
    Navigator.pushReplacementNamed(context, '/current_trip_control',
        arguments: 1);
  }
}
