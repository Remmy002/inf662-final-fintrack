class Categoria {
  static const int idNueva = 0;
  static const String ingreso = 'ingreso';
  static const String egreso = 'egreso';

  final int id;
  final String nombre;
  final String tipo;
  final String? color;

  const Categoria({
    required this.id,
    required this.nombre,
    required this.tipo,
    this.color,
  });

  bool get esIngreso => tipo == ingreso;

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['id'] as int,
      nombre: json['name'] as String,
      tipo: json['type'] as String,
      color: json['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': nombre,
    'type': tipo,
    'color': color,
  };
}
