import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaccion.dart';
import '../providers/favorito_provider.dart';
import '../providers/transaccion_provider.dart';
import '../services/api_exception.dart';
import '../utils/formato.dart';
import '../widgets/dialogos.dart';
import 'transaccion_form_screen.dart';

class TransaccionDetalleScreen extends StatefulWidget {
  final Transaccion transaccion;

  const TransaccionDetalleScreen({super.key, required this.transaccion});

  @override
  State<TransaccionDetalleScreen> createState() =>
      _TransaccionDetalleScreenState();
}

class _TransaccionDetalleScreenState extends State<TransaccionDetalleScreen> {
  late Transaccion _transaccion;

  @override
  void initState() {
    super.initState();
    _transaccion = widget.transaccion;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refrescar());
  }

  /// Pide la versión más reciente a la API (GET /transactions/{id}).
  /// Sin conexión se siguen mostrando los datos que llegaron por el constructor.
  Future<void> _refrescar() async {
    try {
      final nueva = await context.read<TransaccionProvider>().obtener(
        _transaccion.id,
      );
      if (!mounted) return;
      setState(() => _transaccion = nueva);
      await context.read<FavoritoProvider>().sincronizar(nueva);
    } on ApiException {
      // Se mantienen los datos actuales.
    }
  }

  Future<void> _editar() async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TransaccionFormScreen(transaccion: _transaccion),
      ),
    );
    if (cambio == true && mounted) await _refrescar();
  }

  Future<void> _eliminar() async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar movimiento',
      mensaje: '¿Seguro que quieres eliminar este movimiento?',
    );
    if (!ok || !mounted) return;

    final error = await context.read<TransaccionProvider>().eliminar(
      _transaccion.id,
    );
    if (!mounted) return;
    if (error != null) {
      mostrarMensaje(context, error);
      return;
    }
    await context.read<FavoritoProvider>().quitarSiExiste(_transaccion.id);
    if (!mounted) return;
    mostrarMensaje(context, 'Movimiento eliminado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritoProvider>();
    final t = _transaccion;
    final color = t.esIngreso ? Colors.green.shade700 : Colors.red.shade700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(
            icon: Icon(
              favoritos.esFavorito(t.id) ? Icons.star : Icons.star_border,
            ),
            onPressed: () => favoritos.alternar(t),
          ),
          IconButton(icon: const Icon(Icons.edit), onPressed: _editar),
          IconButton(icon: const Icon(Icons.delete), onPressed: _eliminar),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              '${t.esIngreso ? '+' : '-'}${formatoMonto(t.monto)}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _fila(
            Icons.notes,
            'Descripción',
            t.descripcion.isEmpty ? 'Sin descripción' : t.descripcion,
          ),
          _fila(Icons.category, 'Categoría', t.categoriaNombre),
          _fila(
            t.esIngreso ? Icons.trending_up : Icons.trending_down,
            'Tipo',
            t.esIngreso ? 'Ingreso' : 'Egreso',
          ),
          _fila(Icons.calendar_today, 'Fecha', formatoFecha(t.fecha)),
        ],
      ),
    );
  }

  Widget _fila(IconData icono, String titulo, String valor) {
    return ListTile(
      leading: Icon(icono),
      title: Text(titulo),
      subtitle: Text(valor),
    );
  }
}
