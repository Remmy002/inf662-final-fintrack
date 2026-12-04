import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

/// Cliente HTTP único: agrega cabeceras y token, y traduce errores.
class ApiClient {
  ApiClient({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  String? token;

  /// Se llama cuando la API responde 401 con una sesión activa.
  void Function()? alExpirarSesion;

  Future<dynamic> get(String ruta, {Map<String, String>? consulta}) =>
      _enviar('GET', ruta, consulta: consulta);

  Future<dynamic> post(String ruta, {Object? cuerpo}) =>
      _enviar('POST', ruta, cuerpo: cuerpo);

  Future<dynamic> put(String ruta, {Object? cuerpo}) =>
      _enviar('PUT', ruta, cuerpo: cuerpo);

  Future<dynamic> delete(String ruta) => _enviar('DELETE', ruta);

  Future<dynamic> _enviar(
    String metodo,
    String ruta, {
    Map<String, String>? consulta,
    Object? cuerpo,
  }) async {
    var uri = Uri.parse('${ApiConfig.baseUrl}$ruta');
    if (consulta != null && consulta.isNotEmpty) {
      uri = uri.replace(queryParameters: consulta);
    }

    final peticion = http.Request(metodo, uri)
      ..headers['Accept'] = 'application/json'
      ..headers['Content-Type'] = 'application/json';
    if (token != null) {
      peticion.headers['Authorization'] = 'Bearer $token';
    }
    if (cuerpo != null) {
      peticion.body = jsonEncode(cuerpo);
    }

    try {
      final flujo = await _cliente.send(peticion).timeout(ApiConfig.timeout);
      final respuesta = await http.Response.fromStream(flujo);
      return _procesar(respuesta);
    } on TimeoutException {
      throw const ApiException('El servidor tardó demasiado en responder');
    } on SocketException {
      throw const ApiException('Sin conexión con el servidor');
    } on http.ClientException {
      throw const ApiException('No se pudo conectar con el servidor');
    }
  }

  dynamic _procesar(http.Response respuesta) {
    dynamic datos;
    if (respuesta.body.isNotEmpty) {
      try {
        datos = jsonDecode(respuesta.body);
      } on FormatException {
        datos = null;
      }
    }

    final codigo = respuesta.statusCode;
    if (codigo >= 200 && codigo < 300) return datos;

    var mensaje = 'Error inesperado ($codigo)';
    var errores = <String, List<String>>{};

    if (datos is Map<String, dynamic>) {
      if (datos['message'] is String) {
        mensaje = datos['message'] as String;
      }
      if (datos['errors'] is Map) {
        errores = (datos['errors'] as Map).map(
          (clave, valor) => MapEntry(
            clave.toString(),
            (valor as List).map((e) => e.toString()).toList(),
          ),
        );
        if (errores.isNotEmpty && errores.values.first.isNotEmpty) {
          mensaje = errores.values.first.first;
        }
      }
    }

    if (codigo >= 500) {
      mensaje = 'Error del servidor. Intenta de nuevo más tarde';
    }
    if (codigo == 401 && token != null) {
      alExpirarSesion?.call();
    }

    throw ApiException(mensaje, codigo: codigo, errores: errores);
  }
}
