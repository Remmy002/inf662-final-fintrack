import 'package:flutter/foundation.dart';

import '../models/transaccion.dart';
import '../services/local_db.dart';

/// Favoritos guardados en SQLite: se ven aunque no haya conexión.
class FavoritoProvider extends ChangeNotifier {
  FavoritoProvider(this._local);

  final LocalDb _local;

  int? _usuarioId;
  List<Transaccion> _items = [];

  List<Transaccion> get items => List.unmodifiable(_items);

  bool esFavorito(int id) => _items.any((t) => t.id == id);

  Future<void> cargar(int usuarioId) async {
    _usuarioId = usuarioId;
    _items = await _local.listarFavoritos(usuarioId);
    notifyListeners();
  }

  Future<void> alternar(Transaccion transaccion) async {
    final usuarioId = _usuarioId;
    if (usuarioId == null) return;
    if (esFavorito(transaccion.id)) {
      await _local.quitarFavorito(usuarioId, transaccion.id);
    } else {
      await _local.guardarFavorito(usuarioId, transaccion);
    }
    _items = await _local.listarFavoritos(usuarioId);
    notifyListeners();
  }

  /// Actualiza la copia guardada si la transacción ya era favorita.
  Future<void> sincronizar(Transaccion transaccion) async {
    final usuarioId = _usuarioId;
    if (usuarioId == null || !esFavorito(transaccion.id)) return;
    await _local.guardarFavorito(usuarioId, transaccion);
    _items = await _local.listarFavoritos(usuarioId);
    notifyListeners();
  }

  Future<void> quitarSiExiste(int id) async {
    final usuarioId = _usuarioId;
    if (usuarioId == null || !esFavorito(id)) return;
    await _local.quitarFavorito(usuarioId, id);
    _items = await _local.listarFavoritos(usuarioId);
    notifyListeners();
  }

  /// Quita los favoritos de una categoría (al eliminarla, la API borra sus
  /// movimientos y las copias locales quedarían huérfanas).
  Future<void> quitarDeCategoria(int categoriaId) async {
    final usuarioId = _usuarioId;
    if (usuarioId == null) return;
    await _local.quitarFavoritosDeCategoria(usuarioId, categoriaId);
    _items = await _local.listarFavoritos(usuarioId);
    notifyListeners();
  }
}
