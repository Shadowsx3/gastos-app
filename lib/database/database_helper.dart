import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transaccion.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'gastos_app.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transacciones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fecha INTEGER NOT NULL,
        monto REAL NOT NULL,
        motivo TEXT NOT NULL,
        tipo TEXT NOT NULL,
        esta_pago INTEGER
      )
    ''');
  }

  // CRUD Operations
  Future<int> insertTransaccion(Transaccion transaccion) async {
    try {
      final db = await database;
      print('Database path: ${db.path}');
      print('Inserting transaction: ${transaccion.toMap()}');
      final result = await db.insert('transacciones', transaccion.toMap());
      print('Insert result: $result');
      return result;
    } catch (e) {
      print('Error inserting transaction: $e');
      rethrow;
    }
  }

  Future<List<Transaccion>> getAllTransacciones() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transacciones',
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Transaccion.fromMap(maps[i]));
  }

  Future<List<Transaccion>> getTransaccionesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transacciones',
      where: 'fecha >= ? AND fecha <= ?',
      whereArgs: [
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ],
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Transaccion.fromMap(maps[i]));
  }

  Future<List<Transaccion>> getTransaccionesByMonth(int year, int month) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);
    return getTransaccionesByDateRange(startDate, endDate);
  }

  Future<List<Transaccion>> getTransaccionesByDay(DateTime date) async {
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return getTransaccionesByDateRange(startDate, endDate);
  }

  Future<Transaccion?> getTransaccionById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transacciones',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Transaccion.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateTransaccion(Transaccion transaccion) async {
    final db = await database;
    return await db.update(
      'transacciones',
      transaccion.toMap(),
      where: 'id = ?',
      whereArgs: [transaccion.id],
    );
  }

  Future<int> deleteTransaccion(int id) async {
    final db = await database;
    return await db.delete('transacciones', where: 'id = ?', whereArgs: [id]);
  }

  // Statistics methods
  Future<Map<String, double>> getMonthlySummary(int year, int month) async {
    final transacciones = await getTransaccionesByMonth(year, month);

    double totalIngresos = 0;
    double totalEgresos = 0;
    double totalEgresosPagados = 0;
    double totalEgresosNoPagados = 0;

    for (final transaccion in transacciones) {
      if (transaccion.isIngreso) {
        totalIngresos += transaccion.monto;
      } else {
        totalEgresos += transaccion.monto;
        if (transaccion.isPagado) {
          totalEgresosPagados += transaccion.monto;
        } else {
          totalEgresosNoPagados += transaccion.monto;
        }
      }
    }

    return {
      'totalIngresos': totalIngresos,
      'totalEgresos': totalEgresosPagados, // Only paid expenses
      'totalEgresosPagados': totalEgresosPagados,
      'totalEgresosNoPagados': totalEgresosNoPagados,
      'totalEgresosTodos': totalEgresos, // All expenses (paid + unpaid)
      'saldo': totalIngresos - totalEgresosPagados,
      'saldoLuegoDePagos': totalIngresos - totalEgresos,
    };
  }

  Future<List<Map<String, dynamic>>> getMonthlyChartData(
    int year,
    int month,
  ) async {
    final transacciones = await getTransaccionesByMonth(year, month);
    final Map<int, Map<String, double>> dailyData = {};

    // Initialize all days of the month
    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (int day = 1; day <= daysInMonth; day++) {
      dailyData[day] = {'ingresos': 0.0, 'egresos': 0.0, 'saldo': 0.0};
    }

    // Process transactions
    for (final transaccion in transacciones) {
      final day = transaccion.fecha.day;
      if (transaccion.isIngreso) {
        dailyData[day]!['ingresos'] =
            (dailyData[day]!['ingresos']! + transaccion.monto);
      } else {
        dailyData[day]!['egresos'] =
            (dailyData[day]!['egresos']! + transaccion.monto);
      }
      dailyData[day]!['saldo'] =
          dailyData[day]!['ingresos']! - dailyData[day]!['egresos']!;
    }

    // Convert to list
    return dailyData.entries
        .map(
          (entry) => {
            'day': entry.key,
            'ingresos': entry.value['ingresos']!,
            'egresos': entry.value['egresos']!,
            'saldo': entry.value['saldo']!,
          },
        )
        .toList();
  }

  Future<double> getPreviousMonthBalance(int year, int month) async {
    // Get previous month
    final prevMonth = month == 1 ? 12 : month - 1;
    final prevYear = month == 1 ? year - 1 : year;

    final summary = await getMonthlySummary(prevYear, prevMonth);
    return summary['saldoLuegoDePagos'] ?? 0.0;
  }

  Future<List<int>> copyTransactionsToMonth(
    List<int> transactionIds,
    int targetYear,
    int targetMonth,
  ) async {
    final List<int> newTransactionIds = [];

    for (final id in transactionIds) {
      final transaction = await getTransaccionById(id);
      if (transaction != null) {
        // Create a copy with new date (first day of target month)
        final newTransaction = Transaccion(
          id: null, // Let database assign new ID
          fecha: DateTime(targetYear, targetMonth, 1),
          monto: transaction.monto,
          motivo: transaction.motivo,
          tipo: transaction.tipo,
          estaPago: transaction.estaPago,
        );
        final newId = await insertTransaccion(newTransaction);
        newTransactionIds.add(newId);
      }
    }

    return newTransactionIds;
  }

  // Export database
  Future<String> exportDatabase() async {
    final db = await database;
    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();
    final String exportPath = join(
      documentsDirectory.path,
      'gastos_app_export_${DateTime.now().millisecondsSinceEpoch}.db',
    );

    // Copy database to export location
    final File sourceFile = File(db.path);
    await sourceFile.copy(exportPath);

    return exportPath;
  }

  // Import database
  Future<bool> importDatabase(String importPath) async {
    try {
      final db = await database;
      final File importFile = File(importPath);

      if (!await importFile.exists()) {
        throw Exception('Archivo de importación no encontrado');
      }

      // Close current database
      await db.close();
      _database = null;

      // Get the current database path
      final Directory documentsDirectory =
          await getApplicationDocumentsDirectory();
      final String currentDbPath = join(
        documentsDirectory.path,
        'gastos_app.db',
      );

      // Backup current database
      final File currentDbFile = File(currentDbPath);
      if (await currentDbFile.exists()) {
        final String backupPath = join(
          documentsDirectory.path,
          'gastos_app_backup_${DateTime.now().millisecondsSinceEpoch}.db',
        );
        await currentDbFile.copy(backupPath);
      }

      // Copy imported database to current location
      await importFile.copy(currentDbPath);

      // Reinitialize database
      await database;

      return true;
    } catch (e) {
      print('Error importing database: $e');
      return false;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
