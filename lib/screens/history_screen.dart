import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';
import '../models/transaccion.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_card.dart';
import '../widgets/add_transaction_dialog.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  List<Transaccion> _transactions = [];
  bool _isLoading = true;
  String _selectedFilter = 'todos';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);

    try {
      final transactions = await _databaseHelper.getTransaccionesByDateRange(
        _startDate,
        _endDate,
      );

      List<Transaccion> filteredTransactions = transactions;

      // Apply filter
      switch (_selectedFilter) {
        case 'ingresos':
          filteredTransactions = transactions
              .where((t) => t.isIngreso)
              .toList();
          break;
        case 'egresos':
          filteredTransactions = transactions.where((t) => t.isEgreso).toList();
          break;
        case 'pagados':
          filteredTransactions = transactions.where((t) => t.isPagado).toList();
          break;
        case 'no_pagados':
          filteredTransactions = transactions
              .where((t) => t.isNoPagado)
              .toList();
          break;
      }

      setState(() {
        _transactions = filteredTransactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar transacciones: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _exportDatabase,
            tooltip: 'Exportar base de datos',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateRangeSelector(),
          _buildFilterChips(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                ? _buildEmptyState()
                : _buildTransactionsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Card(
      margin: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.date_range),
                const SizedBox(width: AppDimensions.paddingSmall),
                Text('Rango de fechas', style: AppTextStyles.heading3),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectStartDate,
                    child: Container(
                      padding: const EdgeInsets.all(
                        AppDimensions.paddingMedium,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Desde', style: AppTextStyles.bodySmall),
                          Text(
                            AppFormatters.formatDate(_startDate),
                            style: AppTextStyles.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMedium),
                const Icon(Icons.arrow_forward),
                const SizedBox(width: AppDimensions.paddingMedium),
                Expanded(
                  child: InkWell(
                    onTap: _selectEndDate,
                    child: Container(
                      padding: const EdgeInsets.all(
                        AppDimensions.paddingMedium,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hasta', style: AppTextStyles.bodySmall),
                          Text(
                            AppFormatters.formatDate(_endDate),
                            style: AppTextStyles.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loadTransactions,
                icon: const Icon(Icons.search),
                label: const Text('Buscar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'todos', 'label': 'Todos'},
      {'key': 'ingresos', 'label': 'Ingresos'},
      {'key': 'egresos', 'label': 'Egresos'},
      {'key': 'pagados', 'label': 'Pagados'},
      {'key': 'no_pagados', 'label': 'No pagados'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter['key'];
            return Padding(
              padding: const EdgeInsets.only(right: AppDimensions.paddingSmall),
              child: FilterChip(
                label: Text(filter['label']!),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter['key']!;
                  });
                  _loadTransactions();
                },
                selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                checkmarkColor: AppConstants.primaryColor,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: AppConstants.textSecondaryColor,
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Text(
              'No hay transacciones',
              style: AppTextStyles.heading3.copyWith(
                color: AppConstants.textSecondaryColor,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingSmall),
            Text(
              'Agrega tu primera transacción',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsList() {
    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        itemCount: _transactions.length,
        itemBuilder: (context, index) {
          final transaction = _transactions[index];
          return TransactionCard(
            transaction: transaction,
            onTap: () => _showEditTransactionDialog(transaction),
            onDelete: () => _deleteTransaction(transaction),
            onTogglePaid: transaction.isEgreso
                ? () => _togglePaidStatus(transaction)
                : null,
          );
        },
      ),
    );
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: _endDate,
      locale: const Locale('es', 'UY'),
    );

    if (date != null) {
      setState(() {
        _startDate = date;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('es', 'UY'),
    );

    if (date != null) {
      setState(() {
        _endDate = date;
      });
    }
  }

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTransactionDialog(
        onTransactionAdded: () {
          _loadTransactions();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showEditTransactionDialog(Transaccion transaction) {
    showDialog(
      context: context,
      builder: (context) => AddTransactionDialog(
        transaction: transaction,
        onTransactionAdded: () {
          _loadTransactions();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _deleteTransaction(Transaccion transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar esta transacción?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && transaction.id != null) {
      try {
        await _databaseHelper.deleteTransaccion(transaction.id!);
        _loadTransactions();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transacción eliminada')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
        }
      }
    }
  }

  Future<void> _togglePaidStatus(Transaccion transaction) async {
    if (transaction.id != null) {
      try {
        final updatedTransaction = transaction.copyWith(
          estaPago: !transaction.isPagado,
        );
        await _databaseHelper.updateTransaccion(updatedTransaction);
        _loadTransactions();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                updatedTransaction.isPagado
                    ? 'Marcado como pagado'
                    : 'Marcado como no pagado',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
        }
      }
    }
  }

  Future<void> _exportDatabase() async {
    try {
      final exportPath = await _databaseHelper.exportDatabase();

      if (mounted) {
        await Share.shareXFiles([
          XFile(exportPath),
        ], text: 'Base de datos de Gastos App exportada');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Base de datos exportada')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al exportar: $e')));
      }
    }
  }
}
