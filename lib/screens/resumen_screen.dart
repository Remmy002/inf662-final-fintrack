import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/estado.dart';
import '../providers/resumen_provider.dart';
import '../utils/formato.dart';
import '../widgets/estado_error.dart';

class ResumenScreen extends StatefulWidget {
  const ResumenScreen({super.key});

  @override
  State<ResumenScreen> createState() => _ResumenScreenState();
}

class _ResumenScreenState extends State<ResumenScreen> {
  Future<void> _elegirRango() async {
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (rango == null || !mounted) return;
    await context.read<ResumenProvider>().cambiarRango(
      fechaIso(rango.start),
      fechaIso(rango.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumenProvider>();

    switch (provider.estado) {
      case Estado.inicial:
      case Estado.cargando:
        return const Center(child: CircularProgressIndicator());
      case Estado.error:
        return EstadoError(
          mensaje: provider.error ?? 'No se pudo cargar el resumen',
          onReintentar: provider.cargar,
        );
      case Estado.exito:
        final resumen = provider.resumen;
        if (resumen == null) return const SizedBox.shrink();
        final rangoActivo = provider.desde != null && provider.hasta != null;

        return RefreshIndicator(
          onRefresh: provider.cargar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rangoActivo
                          ? '${formatoFecha(provider.desde!)} - ${formatoFecha(provider.hasta!)}'
                          : 'Todo el historial',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (rangoActivo)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Quitar filtro',
                      onPressed: () => provider.cambiarRango(null, null),
                    ),
                  IconButton(
                    icon: const Icon(Icons.date_range),
                    tooltip: 'Filtrar por fechas',
                    onPressed: _elegirRango,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _tarjeta(
                'Ingresos',
                resumen.ingresos,
                Icons.trending_up,
                Colors.green.shade700,
              ),
              _tarjeta(
                'Egresos',
                resumen.egresos,
                Icons.trending_down,
                Colors.red.shade700,
              ),
              _tarjeta(
                'Balance',
                resumen.balance,
                Icons.account_balance_wallet,
                resumen.balance >= 0
                    ? Colors.green.shade700
                    : Colors.red.shade700,
              ),
            ],
          ),
        );
    }
  }

  Widget _tarjeta(String titulo, double valor, IconData icono, Color color) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: color, size: 32),
        title: Text(titulo),
        trailing: Text(
          formatoMonto(valor),
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
