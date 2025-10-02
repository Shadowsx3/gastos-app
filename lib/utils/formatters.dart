import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaccion.dart';
import 'constants.dart';

class AppFormatters {
  // Currency formatting
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'es_UY',
      symbol: AppConstants.currencySymbol,
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat(AppConstants.dateFormat, 'es').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat(AppConstants.monthYearFormat, 'es').format(date);
  }

  static String formatDay(DateTime date) {
    return DateFormat(AppConstants.dayFormat, 'es').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('dd/MM', 'es').format(date);
  }

  // Transaction type formatting
  static String formatTipoTransaccion(TipoTransaccion tipo) {
    switch (tipo) {
      case TipoTransaccion.ingreso:
        return 'Ingreso';
      case TipoTransaccion.egreso:
        return 'Egreso';
    }
  }

  static String formatEstadoPago(bool? estaPago) {
    if (estaPago == null) return '';
    return estaPago ? 'Pagado' : 'No pagado';
  }

  // Get color for transaction
  static Color getTransactionColor(Transaccion transaccion) {
    if (transaccion.isIngreso) {
      return AppConstants.ingresoColor;
    } else {
      return transaccion.isPagado
          ? AppConstants.egresoPagadoColor
          : AppConstants.egresoNoPagadoColor;
    }
  }

  // Get icon for transaction
  static IconData getTransactionIcon(Transaccion transaccion) {
    if (transaccion.isIngreso) {
      return Icons.trending_up;
    } else {
      return transaccion.isPagado ? Icons.check_circle : Icons.pending;
    }
  }

  // Format amount with sign
  static String formatAmountWithSign(double amount, TipoTransaccion tipo) {
    final formatted = formatCurrency(amount.abs());
    return tipo == TipoTransaccion.ingreso ? '+$formatted' : '-$formatted';
  }

  // Get relative date string
  static String getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Hoy';
    } else if (difference == 1) {
      return 'Ayer';
    } else if (difference < 7) {
      return 'Hace $difference días';
    } else if (difference < 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
    } else {
      return formatDate(date);
    }
  }

  // Format month name
  static String getMonthName(int month) {
    final months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return months[month - 1];
  }

  // Format day name
  static String getDayName(DateTime date) {
    final days = [
      'Domingo',
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
    ];
    return days[date.weekday % 7];
  }
}
