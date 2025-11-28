// DOMAIN LAYER: Aggregate Root (La Entidad Principal)
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';

part 'pedido.freezed.dart';

@freezed
sealed class Pedido with _$Pedido {
  const Pedido._(); // Necesario para definir getters

  const factory Pedido({
    required String id,
    required int numPedido,
    required String mesa,
    required DateTime fechaHora,
    required List<LineaPedido> lineas,
  }) = _Pedido;

  /// ✅ Getter calculado: 'cocina' si alguna línea es para cocina, sino 'barra'.
  String get envio =>
      lineas.any((l) => l.envio == 'cocina') ? 'cocina' : 'barra';

  /// ✅ Getter calculado: true si AL MENOS una línea está en marcha.
  bool get enMarcha => lineas.any((linea) => linea.enMarcha);

  /// Getter: solo las líneas que son para cocina.
  List<LineaPedido> get lineasCocina =>
      lineas.where((l) => l.envio == 'cocina').toList();

  /// Getter: true si TODAS las líneas están en marcha.
  bool get todasEnMarcha =>
      lineas.isNotEmpty && lineas.every((linea) => linea.enMarcha);

  /// Getter: cantidad total de líneas.
  int get totalLineas => lineas.length;

  /// Getter: cantidad de líneas en marcha.
  int get lineasEnMarcha => lineas.where((l) => l.enMarcha).length;
}
