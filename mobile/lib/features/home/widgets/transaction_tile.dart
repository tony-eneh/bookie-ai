import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bookie_ai/core/theme/app_colors.dart';
import 'package:bookie_ai/core/utils/currency_formatter.dart';
import 'package:bookie_ai/core/utils/date_formatter.dart';
import 'package:bookie_ai/data/models/transaction_model.dart';
import 'package:bookie_ai/core/motion/motion.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final Transaction transaction;

  String get _displayName =>
      transaction.merchantName ??
      transaction.description ??
      transaction.counterparty ??
      'Transaction';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amountColor = transaction.isTransfer
        ? AppColors.info
        : transaction.isOutflow
            ? AppColors.expense
            : AppColors.accent;
    final sign = transaction.isOutflow ? '-' : '+';
    final categoryIcon = transaction.category?.icon ?? '📦';
    final categoryColor = _parseColor(transaction.category?.color);

    return PressScale(
      child: InkWell(
        onTap: () => context.push('/transactions/${transaction.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  categoryIcon,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (transaction.isRecurring) ...[
                          const Icon(Icons.repeat,
                              size: 13, color: AppColors.info),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            [
                              if (transaction.isTransfer &&
                                  transaction.transferAccountName != null)
                                '${transaction.transferIn ? 'From' : 'To'} ${transaction.transferAccountName}'
                              else
                                transaction.category?.name ??
                                    transaction.subcategory,
                              if (transaction.isRecurring) 'Recurring',
                            ].whereType<String>().join(' · '),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MotionHero(
                    tag: 'transaction-amount-${transaction.id}',
                    child: Text(
                      '$sign${CurrencyFormatter.format(transaction.amount, currency: transaction.currency)}',
                      style: textTheme.bodyLarge?.copyWith(
                        color: amountColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormatter.relative(transaction.occurredAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.surfaceLight;
    try {
      final cleaned = hex.replaceFirst('#', '');
      return Color(int.parse('FF$cleaned', radix: 16));
    } catch (_) {
      return AppColors.surfaceLight;
    }
  }
}
