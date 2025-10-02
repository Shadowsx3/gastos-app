import 'package:flutter/material.dart';
import '../models/transaccion.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class TransactionCard extends StatelessWidget {
  final Transaccion transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePaid;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
    this.onTogglePaid,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppFormatters.getTransactionColor(transaction);
    final icon = AppFormatters.getTransactionIcon(transaction);

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    AppDimensions.borderRadiusSmall,
                  ),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.motivo,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.paddingSmall / 2),
                    Wrap(
                      spacing: AppDimensions.paddingSmall,
                      runSpacing: AppDimensions.paddingSmall / 2,
                      children: [
                        Text(
                          AppFormatters.formatDate(transaction.fecha),
                          style: AppTextStyles.bodySmall,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingSmall,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            AppFormatters.formatTipoTransaccion(
                              transaction.tipo,
                            ),
                            style: AppTextStyles.caption.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (transaction.isEgreso)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.paddingSmall,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (transaction.isPagado
                                          ? AppConstants.egresoPagadoColor
                                          : AppConstants.egresoNoPagadoColor)
                                      .withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppFormatters.formatEstadoPago(
                                transaction.estaPago,
                              ),
                              style: AppTextStyles.caption.copyWith(
                                color: transaction.isPagado
                                    ? AppConstants.egresoPagadoColor
                                    : AppConstants.egresoNoPagadoColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormatters.formatAmountWithSign(
                      transaction.monto,
                      transaction.tipo,
                    ),
                    style: AppTextStyles.currency.copyWith(
                      color: transaction.isIngreso
                          ? AppConstants.ingresoColor
                          : AppConstants.errorColor,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingSmall / 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (transaction.isEgreso && onTogglePaid != null)
                        IconButton(
                          icon: Icon(
                            transaction.isPagado
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: transaction.isPagado
                                ? AppConstants.egresoPagadoColor
                                : AppConstants.egresoNoPagadoColor,
                            size: 20,
                          ),
                          onPressed: onTogglePaid,
                          tooltip: transaction.isPagado
                              ? 'Marcar como no pagado'
                              : 'Marcar como pagado',
                        ),
                      if (onDelete != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: AppConstants.errorColor,
                            size: 20,
                          ),
                          onPressed: onDelete,
                          tooltip: 'Eliminar',
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
