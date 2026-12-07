import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/categoria.dart';
import '../providers/categoria_provider.dart';
import '../providers/estado.dart';
import '../providers/favorito_provider.dart';
import '../providers/transaccion_provider.dart';
import '../widgets/dialogos.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import 'categoria_form_screen.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  Future<void> _eliminar(Categoria categoria) async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar categoría',
      mensaje:
          'Se eliminará "${categoria.nombre}" y también todos los movimientos '
          'que pertenecen a ella.',
    );
    if (!ok || !mounted) return;

    final error = await context.read<CategoriaProvider>().eliminar(
      categoria.id,
    );
    if (!mounted) return;
    if (error != null) {
      mostrarMensaje(context, error);
      return;
    }
    await context.read<FavoritoProvider>().quitarDeCategoria(categoria.id);
    if (!mounted) return;
    mostrarMensaje(context, 'Categoría eliminada');
    context.read<TransaccionProvider>().cargar();
  }

  void _editar(Categoria categoria) {
    Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoriaFormScreen(categoria: categoria),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriaProvider>();

    switch (provider.estado) {
      case Estado.inicial:
      case Estado.cargando:
        return const Center(child: CircularProgressIndicator());
      case Estado.error:
        return EstadoError(
          mensaje: provider.error ?? 'No se pudieron cargar las categorías',
          onReintentar: provider.cargar,
        );
      case Estado.exito:
        if (provider.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: provider.cargar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 320,
                  child: EstadoVacio(
                    icono: Icons.category_outlined,
                    mensaje:
                        'No tienes categorías.\nToca + para crear la primera.',
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: provider.cargar,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: provider.items.length,
            itemBuilder: (context, indice) {
              final categoria = provider.items[indice];
              final color = categoria.esIngreso
                  ? Colors.green.shade700
                  : Colors.red.shade700;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      categoria.esIngreso
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: color,
                    ),
                  ),
                  title: Text(categoria.nombre),
                  subtitle: Text(categoria.esIngreso ? 'Ingreso' : 'Egreso'),
                  onTap: () => _editar(categoria),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _eliminar(categoria),
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}
