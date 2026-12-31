import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/features/sidebar.dart';
import 'package:queue_less/features/top_bar.dart';
import 'package:queue_less/models/order_model.dart';
import 'package:queue_less/screens/cart_screen.dart';
import 'package:queue_less/screens/live_order_status_screen.dart';
import 'package:queue_less/services/order_service.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:queue_less/widgets/empty_state.dart';

class OrdersScreen extends StatefulWidget {
  final Function(int) navigate;
  const OrdersScreen({super.key, required this.navigate});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedFilter = "All";

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: AppColors.background,
      endDrawer: Sidebar(navigate: widget.navigate),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: orderService,
          builder: (context, _) {
            final allOrders = orderService.allOrders;
            final activeOrders = allOrders.where((o) => o.isActive).toList();
            final completedOrders = allOrders.where((o) => !o.isActive).toList();

            List<OrderModel> displayedOrders;
            if (_selectedFilter == "Active") {
              displayedOrders = activeOrders;
            } else if (_selectedFilter == "Completed") {
              displayedOrders = completedOrders;
            } else {
              displayedOrders = allOrders;
            }

            return CustomScrollView(
              slivers: [
                // Top App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TopBar(),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Text(
                              "My Campus Orders",
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.lightMint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${allOrders.length}",
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip("All", allOrders.length),
                              const SizedBox(width: 8),
                              _buildFilterChip("Active", activeOrders.length),
                              const SizedBox(width: 8),
                              _buildFilterChip("Completed", completedOrders.length),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Active Order Highlight (if on All or Active)
                if ((_selectedFilter == "All" || _selectedFilter == "Active") &&
                    activeOrders.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.orange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "CURRENT LIVE ORDER",
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: AppColors.orangeDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildActiveOrderBanner(context, activeOrders.first),
                          const SizedBox(height: 20),
                          if (_selectedFilter == "All") ...[
                            Text(
                              "Past Order History",
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                  ),

                // Order List or Empty State
                if (displayedOrders.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: _selectedFilter == "Active"
                          ? "No Active Orders"
                          : "No Orders Yet",
                      message: _selectedFilter == "Active"
                          ? "You do not have any pending orders in the kitchen. Order from the menu to skip the queue!"
                          : "Your past orders and live meal status will appear here after you place an order.",
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          // When showing All and active order is already featured above, skip it or display regular card
                          final order = displayedOrders[index];
                          if (_selectedFilter == "All" &&
                              activeOrders.isNotEmpty &&
                              order.id == activeOrders.first.id) {
                            return const SizedBox.shrink();
                          }
                          return _buildOrderHistoryCard(context, order);
                        },
                        childCount: displayedOrders.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = label);
      },
      showCheckmark: false,
      avatar: count > 0
          ? Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.white.withValues(alpha: 0.25)
                    : AppColors.lightMint,
                shape: BoxShape.circle,
              ),
              child: Text(
                "$count",
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.white : AppColors.deepGreen,
                ),
              ),
            )
          : null,
      label: Text(label),
      labelStyle: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isSelected ? AppColors.white : AppColors.textPrimary,
      ),
      selectedColor: AppColors.deepGreen,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: isSelected ? AppColors.deepGreen : AppColors.border,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildActiveOrderBanner(BuildContext context, OrderModel order) {
    final remaining = order.remainingMinutes;
    final status = order.status;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LiveOrderStatusScreen(order: order),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.orange.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ORDER ${order.id}",
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.token,
                      style: GoogleFonts.outfit(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.deepGreen,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == OrderStatus.ready
                        ? AppColors.orangeLight
                        : AppColors.lightMint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        status == OrderStatus.ready
                            ? Icons.notifications_active_rounded
                            : Icons.soup_kitchen_rounded,
                        size: 16,
                        color: status == OrderStatus.ready
                            ? AppColors.orangeDark
                            : AppColors.deepGreen,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status == OrderStatus.ready
                            ? "Ready for Pickup!"
                            : remaining > 0
                                ? "Prep: ~${remaining}m"
                                : "Plating food...",
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: status == OrderStatus.ready
                              ? AppColors.orangeDark
                              : AppColors.deepGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: AppColors.deepGreen),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.counter,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    "${order.items.length} items • ₹${order.totalAmount.toStringAsFixed(0)}",
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "Track Live Status",
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.deepGreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHistoryCard(BuildContext context, OrderModel order) {
    final formattedDate =
        "${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} at ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Order ${order.id} • Token ${order.token}",
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    formattedDate,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: order.isActive ? AppColors.lightMint : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.label,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: order.isActive ? AppColors.deepGreen : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Items list summary
          Text(
            order.items.map((i) => "${i.quantity}x ${i.item.name}").join(", "),
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Divider(height: 18, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "₹${order.totalAmount.toStringAsFixed(0)}",
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepGreen,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      OrderService().reorder(order);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Items added to your canteen tray!"),
                          backgroundColor: AppColors.deepGreen,
                          action: SnackBarAction(
                            label: "View Tray",
                            textColor: AppColors.orange,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CartScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded, size: 16),
                    label: const Text("Reorder"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 36),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LiveOrderStatusScreen(order: order),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 36),
                      backgroundColor: AppColors.deepGreen,
                    ),
                    child: const Text("Details"),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
