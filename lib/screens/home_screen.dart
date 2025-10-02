import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:file_picker/file_picker.dart';
import '../database/database_helper.dart';
import '../models/transaccion.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_card.dart';
import '../widgets/add_transaction_dialog.dart';
import '../widgets/copy_transactions_dialog.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  DateTime _currentDate = DateTime.now();
  Map<String, double> _monthlySummary = {};
  List<Map<String, dynamic>> _monthlyChartData = [];
  List<Transaccion> _recentTransactions = [];
  double _previousMonthBalance = 0.0;
  bool _includePreviousMonth = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final summary = await _databaseHelper.getMonthlySummary(
        _currentDate.year,
        _currentDate.month,
      );
      final monthlyChartData = await _databaseHelper.getMonthlyChartData(
        _currentDate.year,
        _currentDate.month,
      );
      final transactions = await _databaseHelper.getTransaccionesByMonth(
        _currentDate.year,
        _currentDate.month,
      );
      final previousBalance = await _databaseHelper.getPreviousMonthBalance(
        _currentDate.year,
        _currentDate.month,
      );

      if (mounted) {
        setState(() {
          _monthlySummary = summary;
          _monthlyChartData = monthlyChartData;
          _recentTransactions = transactions.take(5).toList();
          _previousMonthBalance = previousBalance;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () => _importDatabase(),
          ),
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _showCopyTransactionsDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMonthSelector(),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    _buildMonthlySummary(),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    _buildMonthlyChart(),
                    const SizedBox(height: AppDimensions.paddingMedium),
                    _buildRecentTransactions(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                final newDate = DateTime(
                  _currentDate.month == 1
                      ? _currentDate.year - 1
                      : _currentDate.year,
                  _currentDate.month == 1 ? 12 : _currentDate.month - 1,
                );
                setState(() => _currentDate = newDate);
                _loadData();
              },
            ),
            Column(
              children: [
                Text(
                  AppFormatters.getMonthName(_currentDate.month),
                  style: AppTextStyles.heading2,
                ),
                Text(
                  _currentDate.year.toString(),
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                final newDate = DateTime(
                  _currentDate.month == 12
                      ? _currentDate.year + 1
                      : _currentDate.year,
                  _currentDate.month == 12 ? 1 : _currentDate.month + 1,
                );
                setState(() => _currentDate = newDate);
                _loadData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlySummary() {
    final saldo = _monthlySummary['saldo'] ?? 0.0;
    final totalIngresos = _monthlySummary['totalIngresos'] ?? 0.0;
    final totalEgresos = _monthlySummary['totalEgresos'] ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen del Mes', style: AppTextStyles.heading3),
            const SizedBox(height: AppDimensions.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Saldo',
                    AppFormatters.formatCurrency(saldo),
                    saldo >= 0 ? Colors.blueAccent : AppConstants.errorColor,
                    Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMedium),
                Expanded(
                  child: _buildSummaryItem(
                    'Saldo luego de pagos',
                    AppFormatters.formatCurrency(
                      totalIngresos -
                          (_monthlySummary['totalEgresosTodos'] ?? 0.0),
                    ),
                    (totalIngresos -
                                (_monthlySummary['totalEgresosTodos'] ??
                                    0.0)) >=
                            0
                        ? Colors.blueAccent
                        : AppConstants.errorColor,
                    Icons.account_balance,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Ingresos',
                    AppFormatters.formatCurrency(totalIngresos),
                    AppConstants.ingresoColor,
                    Icons.trending_up,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMedium),
                Expanded(
                  child: _buildSummaryItem(
                    'Egresos',
                    AppFormatters.formatCurrency(totalEgresos),
                    AppConstants.errorColor,
                    Icons.trending_down,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Pendientes',
                    AppFormatters.formatCurrency(
                      (_monthlySummary['totalEgresosNoPagados'] ?? 0.0),
                    ),
                    AppConstants.warningColor,
                    Icons.pending,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMedium),
                Expanded(
                  child: Container(), // Empty space to maintain layout
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            title,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            value,
            style: AppTextStyles.currency.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart() {
    if (_monthlyChartData.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Center(
            child: Text(
              'No hay datos para mostrar',
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Gráfico Mensual', style: AppTextStyles.heading3),
                Row(
                  children: [
                    Text(
                      'Incluir mes anterior:',
                      style: AppTextStyles.bodySmall,
                    ),
                    Switch(
                      value: _includePreviousMonth,
                      onChanged: (value) {
                        setState(() {
                          _includePreviousMonth = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            AppFormatters.formatCurrency(value),
                            style: AppTextStyles.caption,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final day = value.toInt();
                          if (day % 5 == 0 || day == _monthlyChartData.length) {
                            return Text(
                              day.toString(),
                              style: AppTextStyles.caption,
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _monthlyChartData.asMap().entries.map((entry) {
                        double balance = entry.value['saldo'] ?? 0.0;
                        if (_includePreviousMonth && entry.key == 0) {
                          balance += _previousMonthBalance;
                        }
                        return FlSpot(entry.key.toDouble() + 1, balance);
                      }).toList(),
                      isCurved: true,
                      color: AppConstants.primaryColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppConstants.primaryColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_includePreviousMonth && _previousMonthBalance != 0)
              Padding(
                padding: const EdgeInsets.only(top: AppDimensions.paddingSmall),
                child: Text(
                  'Balance del mes anterior: ${AppFormatters.formatCurrency(_previousMonthBalance)}',
                  style: AppTextStyles.caption.copyWith(
                    color: _previousMonthBalance >= 0
                        ? AppConstants.successColor
                        : AppConstants.errorColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Transacciones Recientes', style: AppTextStyles.heading3),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(),
                      ),
                    );
                  },
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            if (_recentTransactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                  child: Text(
                    'No hay transacciones',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                ),
              )
            else
              ..._recentTransactions.map(
                (transaction) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.paddingSmall,
                  ),
                  child: TransactionCard(
                    transaction: transaction,
                    onTap: () => _showEditTransactionDialog(transaction),
                    onDelete: () => _deleteTransaction(transaction),
                    onTogglePaid: transaction.isEgreso
                        ? () => _togglePaidStatus(transaction)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTransactionDialog(
        onTransactionAdded: () {
          _loadData();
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
          _loadData();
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
        _loadData();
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
        _loadData();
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

  void _showCopyTransactionsDialog() {
    showDialog(
      context: context,
      builder: (context) => CopyTransactionsDialog(
        onTransactionsCopied: () {
          _loadData();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _importDatabase() async {
    try {
      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Importar Base de Datos'),
          content: const Text(
            'Esta acción reemplazará todos los datos actuales con los datos del archivo importado. '
            'Se creará una copia de seguridad de los datos actuales. ¿Continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Importar'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      // Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['db'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final String filePath = result.files.single.path!;

        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Importando base de datos...'),
              ],
            ),
          ),
        );

        // Import database
        final success = await _databaseHelper.importDatabase(filePath);

        // Close loading dialog
        if (mounted) Navigator.of(context).pop();

        if (success) {
          // Reload data
          _loadData();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Base de datos importada exitosamente'),
                backgroundColor: AppConstants.successColor,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al importar la base de datos'),
                backgroundColor: AppConstants.errorColor,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }
}
