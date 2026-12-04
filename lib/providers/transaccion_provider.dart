import 'package:flutter/foundation.dart';

import '../models/transaccion.dart';
import '../services/api_exception.dart';
import '../services/transaccion_service.dart';
import 'estado.dart';

class TransaccionProvider extends ChangeNotifier {
  TransaccionProvider(this._servicio);

  final TransaccionService _servicio;

  List<Transaccion> _items = [];
  Estado _estado = Estado.inicial;
  String? _error;
  String? _errorMas;
  bool _cargandoMas = false;
  int _pagina = 0;
  int _ultimaPagina = 1;
  int _total = 0;

  String? _tipo;
  int? _categoriaId;

  List<Transaccion> get items => List.unmodifiable(_items);
  Estado get estado => _estado;
  String? get error => _error;
  String? get errorMas => _errorMas;
  bool get cargandoMas => _cargandoMas;
  bool get hayMas => _pagina < _ultimaPagina;
  int get total => _total;
  String? get tipo => _tipo;
  int? get categoriaId => _categoriaId;

  Future<void> cargar() async {
    _estado = Estado.cargando;
    _error = null;
    _errorMas = null;
    _items = [];
    _pagina = 0;
    _ultimaPagina = 1;
    notifyListeners();
    await _traerPagina(1);
  }

  Future<void> cargarMas() async {
    if (_cargandoMas || _estado != Estado.exito || !hayMas) return;
    _cargandoMas = true;
    _errorMas = null;
    notifyListeners();
    await _traerPagina(_pagina + 1);
  }

  Future<void> cambiarTipo(String? tipo) async {
    _tipo = tipo;
    await cargar();
  }

  Future<void> cambiarCategoria(int? categoriaId) async {
    _categoriaId = categoriaId;
    await cargar();
  }

  Future<void> _traerPagina(int pagina) async {
    try {
      final r = await _servicio.listar(
        pagina: pagina,
        tipo: _tipo,
        categoriaId: _categoriaId,
      );
      _items = pagina == 1 ? r.items : [..._items, ...r.items];
      _pagina = r.paginaActual;
      _ultimaPagina = r.ultimaPagina;
      _total = r.total;
      _estado = Estado.exito;
      _errorMas = null;
    } on ApiException catch (e) {
      if (pagina == 1) {
        _estado = Estado.error;
        _error = e.mensaje;
      } else {
        _errorMas = e.mensaje;
      }
    }
    _cargandoMas = false;
    notifyListeners();
  }

  /// GET /transactions/{id}. Deja pasar la excepción para que la UI decida.
  Future<Transaccion> obtener(int id) => _servicio.obtener(id);

  Future<String?> guardar(Transaccion transaccion) async {
    try {
      if (transaccion.id == Transaccion.idNueva) {
        await _servicio.crear(transaccion);
      } else {
        await _servicio.actualizar(transaccion);
      }
      await _traerPagina(1);
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    }
  }

  Future<String?> eliminar(int id) async {
    try {
      await _servicio.eliminar(id);
      await _traerPagina(1);
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    }
  }
}
