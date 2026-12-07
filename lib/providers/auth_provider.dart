import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/local_db.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._servicio, this._api, this._local) {
    _api.alExpirarSesion = () {
      _cerrarLocal();
    };
  }

  final AuthService _servicio;
  final ApiClient _api;
  final LocalDb _local;

  Usuario? _usuario;
  bool _restaurando = true;
  bool _cargando = false;

  Usuario? get usuario => _usuario;
  bool get restaurando => _restaurando;
  bool get cargando => _cargando;
  bool get autenticado => _usuario != null;

  /// Recupera la sesión guardada en SQLite al abrir la app.
  Future<void> restaurarSesion() async {
    try {
      final token = await _local.leerAjuste('token');
      final datos = await _local.leerAjuste('usuario');
      if (token != null && datos != null) {
        _api.token = token;
        _usuario = Usuario.fromJson(jsonDecode(datos) as Map<String, dynamic>);
      }
    } catch (_) {
      _api.token = null;
      _usuario = null;
    }
    _restaurando = false;
    notifyListeners();
  }

  /// Devuelve null si todo salió bien, o el mensaje de error.
  Future<String?> iniciarSesion(String correo, String password) {
    return _autenticar(() => _servicio.iniciarSesion(correo, password));
  }

  Future<String?> registrar(String nombre, String correo, String password) {
    return _autenticar(() => _servicio.registrar(nombre, correo, password));
  }

  Future<String?> _autenticar(Future<Sesion> Function() accion) async {
    _cargando = true;
    notifyListeners();
    try {
      final sesion = await accion();
      _api.token = sesion.token;
      _usuario = sesion.usuario;
      await _local.guardarAjuste('token', sesion.token);
      await _local.guardarAjuste(
        'usuario',
        jsonEncode(sesion.usuario.toJson()),
      );
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    try {
      await _servicio.cerrarSesion();
    } on ApiException {
      // Si no hay conexión igual cerramos la sesión local.
    }
    await _cerrarLocal();
  }

  Future<void> _cerrarLocal() async {
    _api.token = null;
    _usuario = null;
    await _local.borrarAjuste('token');
    await _local.borrarAjuste('usuario');
    notifyListeners();
  }
}
