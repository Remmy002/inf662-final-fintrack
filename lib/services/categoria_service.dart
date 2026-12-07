import '../models/categoria.dart';
import 'api_client.dart';

class CategoriaService {
  CategoriaService(this._api);

  final ApiClient _api;

  Future<List<Categoria>> listar() async {
    final r = await _api.get('/categories') as Map<String, dynamic>;
    return (r['data'] as List)
        .map((e) => Categoria.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Categoria> crear(Categoria categoria) async {
    final r =
        await _api.post('/categories', cuerpo: categoria.toJson())
            as Map<String, dynamic>;
    return Categoria.fromJson(r['data'] as Map<String, dynamic>);
  }

  Future<Categoria> actualizar(Categoria categoria) async {
    final r =
        await _api.put(
              '/categories/${categoria.id}',
              cuerpo: categoria.toJson(),
            )
            as Map<String, dynamic>;
    return Categoria.fromJson(r['data'] as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _api.delete('/categories/$id');
  }
}
