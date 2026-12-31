import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/models/order_model.dart';
import 'package:queue_less/services/order_service.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:queue_less/widgets/order_status_tracker.dart';
import 'package:queue_less/widgets/pickup_token_badge.dart';

class LiveOrderStatusScreen extends StatefulWidget {
  final OrderModel order;

  const LiveOrderStatusScreen({super.key, required this.order});

  @override
  State<LiveOrderStatusScreen> createState() => _LiveOrderStatusScreenState();
}

class _LiveOrderStatusScreenState extends State<LiveOrderStatusScreen> {
  Timer? _ticker;
  late OrderModel _currentOrder;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
    // Tick every 10 seconds to update live countdown and progress
    _ticker = Timer.periodic(const Duration(seconds: 10), (_) {
      final active = OrderService().allOrders.firstWhere(
            (o) => o.id == _currentOrder.id,
            orElse: () => _currentOrder,
          );
      if (mounted) {
        setState(() {
          _currentOrder = active;
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _currentOrder.status;
    final remaining = _currentOrder.remainingMinutes;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Live Order Tracker",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            // If pushed from checkout, return to home
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, "/home");
            }
          },
        ),
        actions: [
          IconButton(
            tooltip: "Home",
            icon: const Icon(Icons.home_outlined, color: AppColors.deepGreen),
            onPressed: () => Navigator.pushReplacementNamed(context, "/home"),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // Order ID & Status Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ORDER ${_currentOrder.id}",
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: status == OrderStatus.ready
                      ? AppColors.orangeLight
                      : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: status == OrderStatus.ready
                        ? AppColors.orange
                        : AppColors.emerald,
                  ),
                ),
                child: Text(
                  status.label.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: status == OrderStatus.ready
                        ? AppColors.orangeDark
                        : AppColors.deepGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // LARGE & DISTINCTIVE PICKUP TOKEN
          Center(
            child: PickupTokenBadge(
              token: _currentOrder.token,
              subtitle: status == OrderStatus.ready
                  ? "READY FOR PICKUP AT COUNTER"
                  : "ESTIMATED PREP TIME: ${remaining > 0 ? '$remaining mins' : 'Almost Ready!'}",
              isLarge: true,
            ),
          ),
          const SizedBox(height: 20),

          // ESTIMATED WAITING TIME / RUSH BANNER
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: status == OrderStatus.ready
                    ? [AppColors.orange, AppColors.orangeDark]
                    : [AppColors.darkGreen, AppColors.deepGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: (status == OrderStatus.ready
                          ? AppColors.orange
                          : AppColors.deepGreen)
                      .withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    status == OrderStatus.ready
                        ? Icons.notifications_active_rounded
                        : Icons.timelapse_rounded,
                    color: AppColors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status == OrderStatus.ready
                            ? "TOKEN CALLED: PROCEED TO COUNTER"
                            : "LIVE KITCHEN PREPARATION",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: AppColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        status == OrderStatus.ready
                            ? "Your meal is fresh and waiting at the counter!"
                            : remaining > 0
                                ? "Approx. $remaining minutes until ready"
                                : "Plating food at the counter right now...",
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // STEP-BY-STEP PROGRESS TRACKER
          OrderStatusTracker(currentStatus: status),
          const SizedBox(height: 18),

          // PICKUP INSTRUCTIONS CARD
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      color: AppColors.deepGreen,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Pickup Counter & Instructions",
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.pin_drop_rounded,
                        color: AppColors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _currentOrder.counter,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildInstructionRow(
                  Icons.check_circle_outline_rounded,
                  "Show Token ${_currentOrder.token} to the canteen staff at pickup.",
                ),
                const SizedBox(height: 8),
                _buildInstructionRow(
                  Icons.payments_outlined,
                  "Payment Mode: ${_currentOrder.paymentMethod}",
                ),
                if (_currentOrder.note != null &&
                    _currentOrder.note!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildInstructionRow(
                    Icons.notes_rounded,
                    "Remarks: ${_currentOrder.note}",
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ORDERED ITEMS LIST
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order Breakdown",
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ..._currentOrder.items.map((cartItem) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 38,
                            width: 38,
                            color: AppColors.surfaceVariant,
                            child: (cartItem.item.imageUrl != null &&
                                    cartItem.item.imageUrl
                                        .toString()
                                        .trim()
                                        .isNotEmpty)
                                ? Image.network(
                                    cartItem.item.imageUrl.toString(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.fastfood,
                                      size: 18,
                                      color: AppColors.emerald,
                                    ),
                                  )
                                : const Icon(
                                    Icons.fastfood,
                                    size: 18,
                                    color: AppColors.emerald,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cartItem.item.name,
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (cartItem.instructions != null &&
                                  cartItem.instructions!.isNotEmpty)
                                Text(
                                  cartItem.instructions!,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: AppColors.emerald,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          "${cartItem.quantity}x • ₹${cartItem.totalPrice.toStringAsFixed(0)}",
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 20, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total Paid / Payable",
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      "₹${_currentOrder.totalAmount.toStringAsFixed(0)}",
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.deepGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Return Home Button
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushReplacementNamed(context, "/home");
            },
            icon: const Icon(Icons.home_rounded, size: 20),
            label: const Text("Return to Campus Dashboard"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepGreen,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.deepGreen),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
