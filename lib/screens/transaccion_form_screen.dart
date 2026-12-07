import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaccion.dart';
import '../providers/categoria_provider.dart';
import '../providers/transaccion_provider.dart';
import '../utils/formato.dart';
import '../widgets/dialogos.dart';

class TransaccionFormScreen extends StatefulWidget {
  /// Si es null se crea un movimiento nuevo; si no, se edita.
  final Transaccion? transaccion;

  const TransaccionFormScreen({super.key, this.transaccion});

  @override
  State<TransaccionFormScreen> createState() => _TransaccionFormScreenState();
}

class _TransaccionFormScreenState extends State<TransaccionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _montoCtrl;
  late final TextEditingController _descripcionCtrl;
  int? _categoriaId;
  late DateTime _fecha;
  bool _guardando = false;

  bool get _esEdicion => widget.transaccion != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaccion;
    _montoCtrl = TextEditingController(
      text: t == null ? '' : t.monto.toString(),
    );
    _descripcionCtrl = TextEditingController(text: t?.descripcion ?? '');
    _categoriaId = t?.categoriaId;
    _fecha = t == null ? DateTime.now() : DateTime.parse(t.fecha);
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null && mounted) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final categorias = context.read<CategoriaProvider>().items;
    final categoria = categorias.firstWhere((c) => c.id == _categoriaId);
    final monto = double.parse(_montoCtrl.text.trim().replaceAll(',', '.'));

    final transaccion = Transaccion(
      id: widget.transaccion?.id ?? Transaccion.idNueva,
      monto: monto,
      descripcion: _descripcionCtrl.text.trim(),
      fecha: fechaIso(_fecha),
      categoriaId: categoria.id,
      categoriaNombre: categoria.nombre,
      categoriaTipo: categoria.tipo,
    );

    setState(() => _guardando = true);
    final error = await context.read<TransaccionProvider>().guardar(
      transaccion,
    );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      mostrarMensaje(context, error);
      return;
    }
    mostrarMensaje(
      context,
      _esEdicion ? 'Movimiento actualizado' : 'Movimiento registrado',
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final categorias = context.watch<CategoriaProvider>().items;
    final categoriaValida = categorias.any((c) => c.id == _categoriaId)
        ? _categoriaId
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar movimiento' : 'Nuevo movimiento'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (categorias.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Primero crea una categoría en la pestaña "Categorías".',
                  ),
                ),
              DropdownButtonFormField<int>(
                initialValue: categoriaValida,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: categorias
                    .map(
                      (c) => DropdownMenuItem<int>(
                        value: c.id,
                        child: Text('${c.nombre} (${c.tipo})'),
                      ),
                    )
                    .toList(),
                onChanged: (valor) => setState(() => _categoriaId = valor),
                validator: (v) => v == null ? 'Selecciona una categoría' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _montoCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monto (Bs)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final numero = double.tryParse(
                    (v ?? '').trim().replaceAll(',', '.'),
                  );
                  if (numero == null || numero <= 0) {
                    return 'Ingresa un monto mayor que cero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descripcionCtrl,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: _elegirFecha,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(formatoFecha(fechaIso(_fecha))),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
