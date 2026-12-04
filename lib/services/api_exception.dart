class ApiException implements Exception {
  final String mensaje;

  /// Código HTTP. Es null cuando no hubo respuesta (sin conexión, timeout).
  final int? codigo;

  /// Errores de validación por campo (respuesta 422).
  final Map<String, List<String>> errores;

  const ApiException(this.mensaje, {this.codigo, this.errores = const {}});

  bool get esDeRed => codigo == null;

  @override
  String toString() => mensaje;
}
