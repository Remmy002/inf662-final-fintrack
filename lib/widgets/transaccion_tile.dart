import 'package:flutter/material.dart';

import '../models/transaccion.dart';
import '../utils/formato.dart';

class TransaccionTile extends StatelessWidget {
  final Transaccion transaccion;
  final bool esFavorita;
  final VoidCallback onTap;
  final VoidCallback onFavorito;

  const TransaccionTile({
    super.key,
    required this.transaccion,
    required this.esFavorita,
    required this.onTap,
    required this.onFavorito,
  });

  @override
  Widget build(BuildContext context) {
    final color = transaccion.esIngreso
        ? Colors.green.shade700
        : Colors.red.shade700;
    final signo = transaccion.esIngreso ? '+' : '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(
            transaccion.esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(
          transaccion.descripcion.isEmpty
              ? transaccion.categoriaNombre
              : transaccion.descripcion,
        ),
        subtitle: Text(
          '${transaccion.categoriaNombre} · ${formatoFecha(transaccion.fecha)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$signo${formatoMonto(transaccion.monto)}',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: Icon(esFavorita ? Icons.star : Icons.star_border),
              onPressed: onFavorito,
            ),
          ],
        ),
      ),
    );
  }
}
