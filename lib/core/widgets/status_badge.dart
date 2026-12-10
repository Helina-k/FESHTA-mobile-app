import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../data/models/event_booking_model.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
  });

  factory StatusBadge.fromBookingStatus(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return StatusBadge(label: status.label, color: AppColors.warning);
      case BookingStatus.confirmed:
        return StatusBadge(label: status.label, color: AppColors.success);
      case BookingStatus.inProgress:
        return StatusBadge(label: status.label, color: AppColors.info);
      case BookingStatus.completed:
        return StatusBadge(label: status.label, color: AppColors.mutedOlive);
      case BookingStatus.cancelled:
        return StatusBadge(label: status.label, color: AppColors.error);
    }
  }

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall(color: color).copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}
