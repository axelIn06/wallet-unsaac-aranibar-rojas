import 'package:equatable/equatable.dart';

/// Tipo de cambio referencial USD a PEN y EUR normalizado para el dominio.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.baseCode,
    required this.penRate,
    required this.eurRate,
    required this.updatedAtUtc,
  });

  final String baseCode;
  final double penRate;
  final double eurRate;
  final String updatedAtUtc;

  @override
  List<Object?> get props => [baseCode, penRate, eurRate, updatedAtUtc];
}
