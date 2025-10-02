import 'package:equatable/equatable.dart';

enum TipoTransaccion { ingreso, egreso }

class Transaccion extends Equatable {
  final int? id;
  final DateTime fecha;
  final double monto;
  final String motivo;
  final TipoTransaccion tipo;
  final bool? estaPago; // Solo para egresos

  const Transaccion({
    this.id,
    required this.fecha,
    required this.monto,
    required this.motivo,
    required this.tipo,
    this.estaPago,
  });

  @override
  List<Object?> get props => [id, fecha, monto, motivo, tipo, estaPago];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha.millisecondsSinceEpoch,
      'monto': monto,
      'motivo': motivo,
      'tipo': tipo.name,
      'esta_pago': estaPago == null ? null : (estaPago! ? 1 : 0),
    };
  }

  factory Transaccion.fromMap(Map<String, dynamic> map) {
    return Transaccion(
      id: map['id'],
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha']),
      monto: map['monto'].toDouble(),
      motivo: map['motivo'],
      tipo: TipoTransaccion.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoTransaccion.egreso,
      ),
      estaPago: map['esta_pago'] == null ? null : (map['esta_pago'] == 1),
    );
  }

  Transaccion copyWith({
    int? id,
    DateTime? fecha,
    double? monto,
    String? motivo,
    TipoTransaccion? tipo,
    bool? estaPago,
  }) {
    return Transaccion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      monto: monto ?? this.monto,
      motivo: motivo ?? this.motivo,
      tipo: tipo ?? this.tipo,
      estaPago: estaPago ?? this.estaPago,
    );
  }

  // Helper methods
  bool get isIngreso => tipo == TipoTransaccion.ingreso;
  bool get isEgreso => tipo == TipoTransaccion.egreso;
  bool get isPagado => estaPago == true;
  bool get isNoPagado => estaPago == false;
}
