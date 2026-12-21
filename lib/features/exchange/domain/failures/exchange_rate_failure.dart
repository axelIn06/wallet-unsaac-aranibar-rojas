enum ExchangeRateFailureReason {
  network,
  timeout,
  unauthorized,
  notFound,
  server,
  invalidResponse,
  unknown,
}

class ExchangeRateException implements Exception {
  const ExchangeRateException(this.reason, this.message);

  final ExchangeRateFailureReason reason;
  final String message;

  @override
  String toString() => 'ExchangeRateException(${reason.name}): $message';
}

abstract final class ExchangeRateMessages {
  static const String network =
      'Sin conexión para consultar el tipo de cambio.';
  static const String timeout =
      'El servicio de tipo de cambio tardó demasiado.';
  static const String unauthorized =
      'Credencial rechazada por el servicio de tipo de cambio (HTTP 401/403).';
  static const String notFound =
      'No se encontró el recurso de tipo de cambio.';
  static const String server =
      'El servicio de tipo de cambio no está disponible.';
  static const String invalidResponse =
      'La respuesta de tipo de cambio no tiene el formato esperado.';
  static const String unknown =
      'Ocurrió un error inesperado al consultar el tipo de cambio.';
}
