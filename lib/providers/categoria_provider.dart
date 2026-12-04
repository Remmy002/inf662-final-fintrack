import 'package:flutter/foundation.dart';

import '../models/categoria.dart';
import '../services/api_exception.dart';
import '../services/categoria_service.dart';
import 'estado.dart';

class CategoriaProvider extends ChangeNotifier {
  CategoriaProvider(this._servicio);

  final CategoriaService _servicio;

  List<Categoria> _items = [];
  Estado _estado = Estado.inicial;
  String? _error;

  List<Categoria> get items => List.unmodifiable(_items);
  Estado get estado => _estado;
  String? get error => _error;

  Future<void> cargar() async {
    _estado = Estado.cargando;
    _error = null;
    _items = [];
    notifyListeners();
    try {
      _items = await _servicio.listar();
      _estado = Estado.exito;
    } on ApiException catch (e) {
      _error = e.mensaje;
      _estado = Estado.error;
    }
    notifyListeners();
  }

  Future<String?> guardar(Categoria categoria) async {
    try {
      if (categoria.id == Categoria.idNueva) {
        await _servicio.crear(categoria);
      } else {
        await _servicio.actualizar(categoria);
      }
      await _recargarSilencioso();
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    }
  }

  Future<String?> eliminar(int id) async {
    try {
      await _servicio.eliminar(id);
      await _recargarSilencioso();
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    }
  }

  Future<void> _recargarSilencioso() async {
    try {
      _items = await _servicio.listar();
      _estado = Estado.exito;
      notifyListeners();
    } on ApiException {
      // La operación ya se hizo; si falla el refresco, queda la lista anterior.
    }
  }
}
