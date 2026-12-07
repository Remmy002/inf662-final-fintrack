import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorito_provider.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/transaccion_tile.dart';
import 'transaccion_detalle_screen.dart';

/// Lee de SQLite, por eso funciona sin conexión.
class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritoProvider>();

    if (favoritos.items.isEmpty) {
      return const EstadoVacio(
        icono: Icons.star_border,
        mensaje:
            'Aún no tienes favoritos.\nMarca una estrella en un movimiento '
            'para verlo aquí, incluso sin conexión.',
      );
    }

    return ListView.builder(
      itemCount: favoritos.items.length,
      itemBuilder: (context, indice) {
        final transaccion = favoritos.items[indice];
        return TransaccionTile(
          transaccion: transaccion,
          esFavorita: true,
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
    );
  }
}
