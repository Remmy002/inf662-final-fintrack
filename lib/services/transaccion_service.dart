import '../models/pagina_transacciones.dart';
import '../models/transaccion.dart';
import 'api_client.dart';

class TransaccionService {
  TransaccionService(this._api);

  final ApiClient _api;

  Future<PaginaTransacciones> listar({
    int pagina = 1,
    String? tipo,
    int? categoriaId,
  }) async {
    final consulta = <String, String>{'page': '$pagina'};
    if (tipo != null) consulta['type'] = tipo;
    if (categoriaId != null) consulta['category_id'] = '$categoriaId';

    final r =
        await _api.get('/transactions', consulta: consulta)
            as Map<String, dynamic>;
    return PaginaTransacciones.fromJson(r);
  }

  Future<Transaccion> obtener(int id) async {
    final r = await _api.get('/transactions/$id') as Map<String, dynamic>;
    return Transaccion.fromJson(r['data'] as Map<String, dynamic>);
  }

  Future<Transaccion> crear(Transaccion transaccion) async {
    final r =
        await _api.post('/transactions', cuerpo: transaccion.toJson())
            as Map<String, dynamic>;
    return Transaccion.fromJson(r['data'] as Map<String, dynamic>);
  }

  Future<Transaccion> actualizar(Transaccion transaccion) async {
    final r =
        await _api.put(
              '/transactions/${transaccion.id}',
              cuerpo: transaccion.toJson(),
            )
            as Map<String, dynamic>;
    return Transaccion.fromJson(r['data'] as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _api.delete('/transactions/$id');
  }
}
