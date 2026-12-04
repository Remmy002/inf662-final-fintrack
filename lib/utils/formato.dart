String formatoMonto(double valor) => 'Bs ${valor.toStringAsFixed(2)}';

/// Convierte 2026-12-08 en 08/12/2026.
String formatoFecha(String iso) {
  final partes = iso.split('-');
  if (partes.length != 3) return iso;
  return '${partes[2]}/${partes[1]}/${partes[0]}';
}

/// Convierte un DateTime en 2026-12-08 (formato que espera la API).
String fechaIso(DateTime fecha) {
  final a = fecha.year.toString().padLeft(4, '0');
  final m = fecha.month.toString().padLeft(2, '0');
  final d = fecha.day.toString().padLeft(2, '0');
  return '$a-$m-$d';
}
