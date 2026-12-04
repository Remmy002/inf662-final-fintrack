import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/categoria_provider.dart';
import 'providers/favorito_provider.dart';
import 'providers/resumen_provider.dart';
import 'providers/transaccion_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/categoria_service.dart';
import 'services/local_db.dart';
import 'services/resumen_service.dart';
import 'services/transaccion_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiClient();
  final localDb = LocalDb.instancia;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(AuthService(api), api, localDb)..restaurarSesion(),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoriaProvider(CategoriaService(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => TransaccionProvider(TransaccionService(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => ResumenProvider(ResumenService(api)),
        ),
        ChangeNotifierProvider(create: (_) => FavoritoProvider(localDb)),
      ],
      child: const FinTrackApp(),
    ),
  );
}

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const _Raiz(),
    );
  }
}

/// Decide qué pantalla mostrar según haya sesión o no.
class _Raiz extends StatelessWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.restaurando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.autenticado ? const HomeScreen() : const LoginScreen();
  }
}
