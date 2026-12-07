import '../models/usuario.dart';
import 'api_client.dart';

class Sesion {
  final Usuario usuario;
  final String token;

  const Sesion({required this.usuario, required this.token});
}

class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<Sesion> iniciarSesion(String correo, String password) async {
    final r =
        await _api.post(
              '/login',
              cuerpo: {'email': correo, 'password': password},
            )
            as Map<String, dynamic>;
    return _sesion(r);
  }

  Future<Sesion> registrar(
    String nombre,
    String correo,
    String password,
  ) async {
    final r =
        await _api.post(
              '/register',
              cuerpo: {
                'name': nombre,
                'email': correo,
                'password': password,
                'password_confirmation': password,
              },
            )
            as Map<String, dynamic>;
    return _sesion(r);
  }

  Future<void> cerrarSesion() async {
    await _api.post('/logout');
  }

  Sesion _sesion(Map<String, dynamic> r) {
    return Sesion(
      usuario: Usuario.fromJson(r['user'] as Map<String, dynamic>),
      token: r['token'] as String,
    );
  }
}
