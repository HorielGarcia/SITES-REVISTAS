import 'package:flutter/material.dart';

import '../enums.dart';
import '../theme/app_colors.dart';

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  Color get _color => switch (status) {
        OrderStatus.pending => AppColors.statusPending,
        OrderStatus.searchingProfessional => AppColors.statusSearching,
        OrderStatus.quoted => AppColors.statusQuoted,
        OrderStatus.accepted => AppColors.statusAccepted,
        OrderStatus.inProgress => AppColors.statusInProgress,
        OrderStatus.completed => AppColors.statusCompleted,
        OrderStatus.cancelled => AppColors.statusCancelled,
        OrderStatus.disputed => AppColors.statusDisputed,
      };

  @override
  Widget build(BuildContext context) {
    final Color color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
