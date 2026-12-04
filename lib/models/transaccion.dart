class Transaccion {
  /// Id 0 significa "todavía no existe en la API" (se usa al crear).
  static const int idNueva = 0;

  final int id;
  final double monto;
  final String descripcion;
  final String fecha; // yyyy-MM-dd
  final int categoriaId;
  final String categoriaNombre;
  final String categoriaTipo;

  const Transaccion({
    required this.id,
    required this.monto,
    required this.descripcion,
    required this.fecha,
    required this.categoriaId,
    required this.categoriaNombre,
    required this.categoriaTipo,
  });

  bool get esIngreso => categoriaTipo == 'ingreso';

  /// Desde la respuesta de la API.
  factory Transaccion.fromJson(Map<String, dynamic> json) {
    final categoria = json['category'] as Map<String, dynamic>;
    return Transaccion(
      id: json['id'] as int,
      monto: double.parse(json['amount'].toString()),
      descripcion: (json['description'] as String?) ?? '',
      fecha: json['transaction_date'] as String,
      categoriaId: categoria['id'] as int,
      categoriaNombre: categoria['name'] as String,
      categoriaTipo: categoria['type'] as String,
    );
  }

  /// Cuerpo que se envía a la API al crear o editar.
  Map<String, dynamic> toJson() => {
    'category_id': categoriaId,
    'amount': monto,
    'description': descripcion,
    'transaction_date': fecha,
  };

  /// Para guardar como favorito en SQLite.
  Map<String, Object?> toMap() => {
    'id': id,
    'amount': monto,
    'description': descripcion,
    'transaction_date': fecha,
    'categoria_id': categoriaId,
    'categoria_nombre': categoriaNombre,
    'categoria_tipo': categoriaTipo,
  };

  factory Transaccion.fromMap(Map<String, Object?> map) {
    return Transaccion(
      id: map['id'] as int,
      monto: (map['amount'] as num).toDouble(),
      descripcion: map['description'] as String,
      fecha: map['transaction_date'] as String,
      categoriaId: map['categoria_id'] as int,
      categoriaNombre: map['categoria_nombre'] as String,
      categoriaTipo: map['categoria_tipo'] as String,
    );
  }
}
