import 'transaccion.dart';

/// Una página de resultados de GET /transactions (paginado de 15 en 15).
class PaginaTransacciones {
  final List<Transaccion> items;
  final int paginaActual;
  final int ultimaPagina;
  final int total;

  const PaginaTransacciones({
    required this.items,
    required this.paginaActual,
    required this.ultimaPagina,
    required this.total,
  });

  factory PaginaTransacciones.fromJson(Map<String, dynamic> json) {
    final meta = (json['meta'] as Map<String, dynamic>?) ?? {};
    final datos = (json['data'] as List)
        .map((e) => Transaccion.fromJson(e as Map<String, dynamic>))
        .toList();
    return PaginaTransacciones(
      items: datos,
      paginaActual: (meta['current_page'] as int?) ?? 1,
      ultimaPagina: (meta['last_page'] as int?) ?? 1,
      total: (meta['total'] as int?) ?? datos.length,
    );
  }
}
