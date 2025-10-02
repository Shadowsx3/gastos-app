import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaccion.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class AddTransactionDialog extends StatefulWidget {
  final Transaccion? transaction;
  final VoidCallback? onTransactionAdded;

  const AddTransactionDialog({
    super.key,
    this.transaction,
    this.onTransactionAdded,
  });

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _motivoController = TextEditingController();
  final _databaseHelper = DatabaseHelper();

  TipoTransaccion _tipo = TipoTransaccion.egreso;
  DateTime _fecha = DateTime.now();
  bool _estaPago = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _montoController.text = widget.transaction!.monto.toString();
      _motivoController.text = widget.transaction!.motivo;
      _tipo = widget.transaction!.tipo;
      _fecha = widget.transaction!.fecha;
      _estaPago = widget.transaction!.estaPago ?? false;
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaction != null;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Transacción' : 'Nueva Transacción'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tipo de transacción
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<TipoTransaccion>(
                      title: const Text('Ingreso'),
                      value: TipoTransaccion.ingreso,
                      groupValue: _tipo,
                      onChanged: (value) {
                        setState(() {
                          _tipo = value!;
                          if (_tipo == TipoTransaccion.ingreso) {
                            _estaPago = false;
                          }
                        });
                      },
                      activeColor: AppConstants.ingresoColor,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<TipoTransaccion>(
                      title: const Text('Egreso'),
                      value: TipoTransaccion.egreso,
                      groupValue: _tipo,
                      onChanged: (value) {
                        setState(() {
                          _tipo = value!;
                        });
                      },
                      activeColor: AppConstants.errorColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.paddingMedium),

              // Fecha
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadius,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: AppDimensions.paddingSmall),
                      Text(
                        AppFormatters.formatDate(_fecha),
                        style: AppTextStyles.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.paddingMedium),

              // Monto
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto (UYU)',
                  prefixText: 'UYU ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un monto';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Monto inválido';
                  }
                  if (double.parse(value) <= 0) {
                    return 'El monto debe ser mayor a 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.paddingMedium),

              // Motivo
              TextFormField(
                controller: _motivoController,
                decoration: const InputDecoration(
                  labelText: 'Motivo',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un motivo';
                  }
                  return null;
                },
              ),

              // Estado de pago (solo para egresos)
              if (_tipo == TipoTransaccion.egreso) ...[
                const SizedBox(height: AppDimensions.paddingMedium),
                CheckboxListTile(
                  title: const Text('¿Está pagado?'),
                  value: _estaPago,
                  onChanged: (value) {
                    setState(() {
                      _estaPago = value ?? false;
                    });
                  },
                  activeColor: AppConstants.egresoPagadoColor,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveTransaction,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEditing ? 'Actualizar' : 'Guardar'),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('es', 'UY'),
    );

    if (date != null) {
      setState(() {
        _fecha = date;
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final monto = double.parse(_montoController.text);
      final transaccion = Transaccion(
        id: widget.transaction?.id,
        fecha: _fecha,
        monto: monto,
        motivo: _motivoController.text.trim(),
        tipo: _tipo,
        estaPago: _tipo == TipoTransaccion.egreso ? _estaPago : null,
      );

      print('Saving transaction: ${transaccion.toMap()}'); // Debug

      if (widget.transaction != null) {
        // Update existing transaction
        await _databaseHelper.updateTransaccion(transaccion);
        print('Transaction updated successfully');
      } else {
        // Insert new transaction
        final id = await _databaseHelper.insertTransaccion(transaccion);
        print('Transaction inserted with ID: $id');
      }

      // Then call the callback
      if (widget.onTransactionAdded != null) {
        widget.onTransactionAdded!();
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.transaction != null
                  ? 'Transacción actualizada'
                  : 'Transacción agregada',
            ),
          ),
        );
      }
    } catch (e) {
      print('Error saving transaction: $e'); // Debug
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
