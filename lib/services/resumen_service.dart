import '../models/resumen.dart';
import 'api_client.dart';

class ResumenService {
  ResumenService(this._api);

  final ApiClient _api;

  Future<Resumen> obtener({String? desde, String? hasta}) async {
    final consulta = <String, String>{};
    if (desde != null) consulta['from'] = desde;
    if (hasta != null) consulta['to'] = hasta;

    final r =
        await _api.get('/summary', consulta: consulta) as Map<String, dynamic>;
    return Resumen.fromJson(r);
  }
}
