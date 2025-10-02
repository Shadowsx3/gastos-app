import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/transaccion.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class CopyTransactionsDialog extends StatefulWidget {
  final VoidCallback onTransactionsCopied;

  const CopyTransactionsDialog({super.key, required this.onTransactionsCopied});

  @override
  State<CopyTransactionsDialog> createState() => _CopyTransactionsDialogState();
}

class _CopyTransactionsDialogState extends State<CopyTransactionsDialog> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  DateTime _sourceDate = DateTime.now();
  DateTime _targetDate = DateTime.now();
  List<Transaccion> _sourceTransactions = [];
  Set<int> _selectedTransactionIds = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSourceTransactions();
  }

  Future<void> _loadSourceTransactions() async {
    setState(() => _isLoading = true);

    try {
      final transactions = await _databaseHelper.getTransaccionesByMonth(
        _sourceDate.year,
        _sourceDate.month,
      );

      if (mounted) {
        setState(() {
          _sourceTransactions = transactions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar transacciones: $e')),
        );
      }
    }
  }

  Future<void> _copyTransactions() async {
    if (_selectedTransactionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos una transacción')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final copiedIds = await _databaseHelper.copyTransactionsToMonth(
        _selectedTransactionIds.toList(),
        _targetDate.year,
        _targetDate.month,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${copiedIds.length} transacciones copiadas exitosamente',
            ),
          ),
        );
        widget.onTransactionsCopied();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al copiar transacciones: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Copiar Transacciones', style: AppTextStyles.heading2),
            const SizedBox(height: AppDimensions.paddingMedium),

            // Source month selector
            Row(
              children: [
                Text('Mes origen:', style: AppTextStyles.bodyMedium),
                const SizedBox(width: AppDimensions.paddingSmall),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectSourceDate(),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppConstants.textSecondaryColor,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadius,
                        ),
                      ),
                      child: Text(
                        '${AppFormatters.getMonthName(_sourceDate.month)} ${_sourceDate.year}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingSmall),

            // Target month selector
            Row(
              children: [
                Text('Mes destino:', style: AppTextStyles.bodyMedium),
                const SizedBox(width: AppDimensions.paddingSmall),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTargetDate(),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppConstants.textSecondaryColor,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadius,
                        ),
                      ),
                      child: Text(
                        '${AppFormatters.getMonthName(_targetDate.month)} ${_targetDate.year}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),

            // Transactions list
            Text(
              'Selecciona las transacciones a copiar:',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSmall),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _sourceTransactions.isEmpty
                  ? Center(
                      child: Text(
                        'No hay transacciones en el mes seleccionado',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppConstants.textSecondaryColor,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _sourceTransactions.length,
                      itemBuilder: (context, index) {
                        final transaction = _sourceTransactions[index];
                        final isSelected = _selectedTransactionIds.contains(
                          transaction.id,
                        );

                        return CheckboxListTile(
                          title: Text(
                            transaction.motivo,
                            style: AppTextStyles.bodyMedium,
                          ),
                          subtitle: Row(
                            children: [
                              Text(
                                AppFormatters.formatCurrency(transaction.monto),
                                style: AppTextStyles.currency.copyWith(
                                  color: transaction.isIngreso
                                      ? AppConstants.ingresoColor
                                      : AppConstants.errorColor,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.paddingSmall),
                              Text(
                                AppFormatters.formatDate(transaction.fecha),
                                style: AppTextStyles.caption,
                              ),
                              if (transaction.isEgreso)
                                Container(
                                  margin: const EdgeInsets.only(
                                    left: AppDimensions.paddingSmall,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.paddingSmall,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: transaction.isPagado
                                        ? AppConstants.successColor.withOpacity(
                                            0.1,
                                          )
                                        : AppConstants.warningColor.withOpacity(
                                            0.1,
                                          ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    transaction.isPagado
                                        ? 'Pagado'
                                        : 'Pendiente',
                                    style: AppTextStyles.caption.copyWith(
                                      color: transaction.isPagado
                                          ? AppConstants.successColor
                                          : AppConstants.warningColor,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          value: isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedTransactionIds.add(transaction.id!);
                              } else {
                                _selectedTransactionIds.remove(transaction.id);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),

            const SizedBox(height: AppDimensions.paddingMedium),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _copyTransactions,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('Copiar (${_selectedTransactionIds.length})'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectSourceDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _sourceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _sourceDate) {
      setState(() {
        _sourceDate = picked;
        _selectedTransactionIds.clear();
      });
      _loadSourceTransactions();
    }
  }

  Future<void> _selectTargetDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != _targetDate) {
      setState(() {
        _targetDate = picked;
      });
    }
  }
}
