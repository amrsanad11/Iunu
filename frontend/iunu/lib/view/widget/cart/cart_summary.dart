import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CartSummary extends StatelessWidget {
  final String subtotal;
  final String tax;
  final String shipping;
  final String total;

  const CartSummary({
    Key? key,
    required this.subtotal,
    required this.tax,
    required this.shipping,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildRow('Subtotal', subtotal),
          const SizedBox(height: 8),
          _buildRow('Tax (15%)', tax),
          const SizedBox(height: 8),
          _buildRow(
            'Shipping',
            shipping,
            subtitle: shipping == 0 ? 'Free' : null,
          ),
          const Divider(height: 24),
          _buildRow('Total', total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String amount, {
    bool isTotal = false,
    String? subtitle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: isTotal
                  ? AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    )
                  : AppTextStyles.bodyMedium,
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.success,
                ),
              ),
          ],
        ),
        Text(
          '\$${amount}',
          style: isTotal
              ? AppTextStyles.price
              : AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
