import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/categoria_provider.dart';
import '../providers/favorito_provider.dart';
import '../providers/resumen_provider.dart';
import '../providers/transaccion_provider.dart';
import '../widgets/dialogos.dart';
import 'categoria_form_screen.dart';
import 'categorias_screen.dart';
import 'favoritos_screen.dart';
import 'resumen_screen.dart';
import 'transaccion_form_screen.dart';
import 'transacciones_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titulos = ['Movimientos', 'Categorías', 'Resumen', 'Favoritos'];
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final usuario = context.read<AuthProvider>().usuario;
      if (usuario != null) {
        context.read<FavoritoProvider>().cargar(usuario.id);
      }
      context.read<CategoriaProvider>().cargar();
      context.read<TransaccionProvider>().cargar();
      context.read<ResumenProvider>().cargar();
    });
  }

  Future<void> _cerrarSesion() async {
    final ok = await confirmar(
      context,
      titulo: 'Cerrar sesión',
      mensaje: '¿Quieres salir de tu cuenta?',
      textoConfirmar: 'Salir',
    );
    if (!ok || !mounted) return;
    await context.read<AuthProvider>().cerrarSesion();
  }

  void _seleccionar(int indice) {
    setState(() => _indice = indice);
    if (indice == 2) context.read<ResumenProvider>().cargar();
  }

  Future<void> _nuevaTransaccion() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TransaccionFormScreen()),
    );
    if (!mounted) return;
    context.read<ResumenProvider>().cargar();
  }

  void _nuevaCategoria() {
    Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CategoriaFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indice]),
        actions: [
          if (usuario != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(child: Text(usuario.nombre)),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: IndexedStack(
        index: _indice,
        children: const [
          TransaccionesScreen(),
          CategoriasScreen(),
          ResumenScreen(),
          FavoritosScreen(),
        ],
      ),
      floatingActionButton: switch (_indice) {
        0 => FloatingActionButton(
          onPressed: _nuevaTransaccion,
          child: const Icon(Icons.add),
        ),
        1 => FloatingActionButton(
          onPressed: _nuevaCategoria,
          child: const Icon(Icons.add),
        ),
        _ => null,
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: _seleccionar,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Movimientos',
          ),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'Categorías',
          ),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Resumen'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Favoritos'),
        ],
      ),
    );
  }
}
