import 'package:flutter/foundation.dart';

import '../models/resumen.dart';
import '../services/api_exception.dart';
import '../services/resumen_service.dart';
import 'estado.dart';

class ResumenProvider extends ChangeNotifier {
  ResumenProvider(this._servicio);

  final ResumenService _servicio;

  Resumen? _resumen;
  Estado _estado = Estado.inicial;
  String? _error;
  String? _desde;
  String? _hasta;

  Resumen? get resumen => _resumen;
  Estado get estado => _estado;
  String? get error => _error;
  String? get desde => _desde;
  String? get hasta => _hasta;

  Future<void> cargar() async {
    _estado = Estado.cargando;
    _error = null;
    notifyListeners();
    try {
      _resumen = await _servicio.obtener(desde: _desde, hasta: _hasta);
      _estado = Estado.exito;
    } on ApiException catch (e) {
      _error = e.mensaje;
      _estado = Estado.error;
    }
    notifyListeners();
  }

  Future<void> cambiarRango(String? desde, String? hasta) async {
    _desde = desde;
    _hasta = hasta;
    await cargar();
  }
}
