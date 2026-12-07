import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/categoria.dart';
import '../providers/categoria_provider.dart';
import '../providers/estado.dart';
import '../providers/favorito_provider.dart';
import '../providers/transaccion_provider.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/transaccion_tile.dart';
import 'transaccion_detalle_screen.dart';

class TransaccionesScreen extends StatefulWidget {
  const TransaccionesScreen({super.key});

  @override
  State<TransaccionesScreen> createState() => _TransaccionesScreenState();
}

class _TransaccionesScreenState extends State<TransaccionesScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        context.read<TransaccionProvider>().cargarMas();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransaccionProvider>();
    final categorias = context.watch<CategoriaProvider>().items;
    final categoriaSeleccionada =
        categorias.any((c) => c.id == provider.categoriaId)
        ? provider.categoriaId
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: provider.tipo == null,
                      onSelected: (_) => provider.cambiarTipo(null),
                    ),
                    ChoiceChip(
                      label: const Text('Ingresos'),
                      selected: provider.tipo == Categoria.ingreso,
                      onSelected: (_) =>
                          provider.cambiarTipo(Categoria.ingreso),
                    ),
                    ChoiceChip(
                      label: const Text('Egresos'),
                      selected: provider.tipo == Categoria.egreso,
                      onSelected: (_) => provider.cambiarTipo(Categoria.egreso),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButton<int?>(
            isExpanded: true,
            value: categoriaSeleccionada,
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Todas las categorías'),
              ),
              ...categorias.map(
                (c) =>
                    DropdownMenuItem<int?>(value: c.id, child: Text(c.nombre)),
              ),
            ],
            onChanged: provider.cambiarCategoria,
          ),
        ),
        Expanded(child: _contenido(provider)),
      ],
    );
  }

  Widget _contenido(TransaccionProvider provider) {
    switch (provider.estado) {
      case Estado.inicial:
      case Estado.cargando:
        return const Center(child: CircularProgressIndicator());
      case Estado.error:
        return EstadoError(
          mensaje: provider.error ?? 'No se pudieron cargar los datos',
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
                    icono: Icons.receipt_long,
                    mensaje:
                        'No hay movimientos.\nToca + para registrar el primero.',
                  ),
                ),
              ],
            ),
          );
        }
        final favoritos = context.watch<FavoritoProvider>();
        return RefreshIndicator(
          onRefresh: provider.cargar,
          child: ListView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: provider.items.length + 1,
            itemBuilder: (context, indice) {
              if (indice == provider.items.length) {
                return _pie(provider);
              }
              final transaccion = provider.items[indice];
              return TransaccionTile(
                transaccion: transaccion,
                esFavorita: favoritos.esFavorito(transaccion.id),
                onFavorito: () => favoritos.alternar(transaccion),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TransaccionDetalleScreen(transaccion: transaccion),
                  ),
                ),
              );
            },
          ),
        );
    }
  }

  Widget _pie(TransaccionProvider provider) {
    if (provider.cargandoMas) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.errorMas != null) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Center(
          child: TextButton.icon(
            onPressed: provider.cargarMas,
            icon: const Icon(Icons.refresh),
            label: Text('${provider.errorMas}. Reintentar'),
          ),
        ),
      );
    }
    return const SizedBox(height: 80);
  }
}
