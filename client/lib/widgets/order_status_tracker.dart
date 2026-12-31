import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/models/order_model.dart';
import 'package:queue_less/theme/app_colors.dart';

class OrderStatusTracker extends StatelessWidget {
  final OrderStatus currentStatus;

  const OrderStatusTracker({
    super.key,
    required this.currentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final activeIndex = currentStatus.stepIndex;

    final steps = [
      {"label": "Placed", "icon": Icons.receipt_long_rounded},
      {"label": "Preparing", "icon": Icons.soup_kitchen_rounded},
      {"label": "Ready", "icon": Icons.takeout_dining_rounded},
      {"label": "Collected", "icon": Icons.check_circle_rounded},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Live Progress Tracker",
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: currentStatus == OrderStatus.ready
                      ? AppColors.orangeLight
                      : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: currentStatus == OrderStatus.ready
                            ? AppColors.orange
                            : AppColors.deepGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentStatus.label,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: currentStatus == OrderStatus.ready
                            ? AppColors.orangeDark
                            : AppColors.deepGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(steps.length * 2 - 1, (index) {
              if (index.isEven) {
                final stepIndex = index ~/ 2;
                final isCompleted = stepIndex < activeIndex;
                final isCurrent = stepIndex == activeIndex;
                final step = steps[stepIndex];

                Color bgColor;
                Color iconColor;
                if (isCurrent) {
                  bgColor = AppColors.orange;
                  iconColor = AppColors.white;
                } else if (isCompleted) {
                  bgColor = AppColors.deepGreen;
                  iconColor = AppColors.white;
                } else {
                  bgColor = AppColors.surfaceVariant;
                  iconColor = AppColors.textMuted;
                }

                return Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: bgColor,
                          shape: BoxShape.circle,
                          border: isCurrent
                              ? Border.all(
                                  color: AppColors.orange.withValues(alpha: 0.35),
                                  width: 4,
                                )
                              : null,
                          boxShadow: isCurrent
                              ? [
                                  BoxShadow(
                                    color: AppColors.orange.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          step["icon"] as IconData,
                          size: 18,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step["label"] as String,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrent
                              ? AppColors.orangeDark
                              : (isCompleted
                                  ? AppColors.deepGreen
                                  : AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                final segmentIndex = index ~/ 2;
                final isCompleted = segmentIndex < activeIndex;

                return Expanded(
                  flex: 2,
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.deepGreen
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }
            }),
          ),
        ],
      ),
    );
  }
}
