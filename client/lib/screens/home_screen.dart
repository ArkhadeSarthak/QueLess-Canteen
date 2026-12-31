import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/features/sidebar.dart';
import 'package:queue_less/features/top_bar.dart';
import 'package:queue_less/features/update_food_item.dart';
import 'package:queue_less/models/food_items_model.dart';
import 'package:queue_less/models/order_model.dart';
import 'package:queue_less/screens/food_details_screen.dart';
import 'package:queue_less/screens/live_order_status_screen.dart';
import 'package:queue_less/screens/new_food_item_screen.dart';
import 'package:queue_less/services/food_services.dart';
import 'package:queue_less/services/order_service.dart';
import 'package:queue_less/services/permission_service.dart';
import 'package:queue_less/services/token_services.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:queue_less/widgets/cart_bottom_bar.dart';
import 'package:queue_less/widgets/empty_state.dart';
import 'package:queue_less/widgets/food_card.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) navigate;
  const HomeScreen({super.key, required this.navigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FoodServices _foodServices = FoodServices();
  final OrderService _orderService = OrderService();

  late Future<List<GetAllFoodItemsModel>> _foodItemsFuture;
  List<GetAllFoodItemsModel> _allFoodItems = [];

  final List<Map<String, dynamic>> _categories = [
    {"icon": Icons.stars_rounded, "text": "All"},
    {"icon": Icons.cookie_outlined, "text": "Snacks"},
    {"icon": Icons.lunch_dining_rounded, "text": "Meals"},
    {"icon": Icons.local_cafe_outlined, "text": "Beverages"},
  ];

  String _selectedCategory = "All";
  String _searchText = "";
  Map<String, dynamic>? _user;
  bool _isStaff = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchFoodItems();
    PermissionService.requestAllPermissions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final userJson = await getUserJson();
    if (!mounted) return;
    setState(() {
      _user = userJson;
      final role = userJson?["role"]?.toString().toLowerCase();
      _isStaff = role == "chief" || role == "administrator";
    });
  }

  Future<void> _fetchFoodItems() async {
    setState(() {
      _foodItemsFuture = _foodServices.featchFoodItems().then((items) {
        _allFoodItems = items;
        return items;
      });
    });
  }

  Future<void> _deleteFoodItem(int id) async {
    try {
      await _foodServices.deleteFoodItem(id);
      if (!mounted) return;
      setState(() {
        _allFoodItems.removeWhere((item) => item.id == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Food item deleted successfully"),
          backgroundColor: AppColors.deepGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _confirmDelete(GetAllFoodItemsModel item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Delete ${item.name}?",
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w700,
              color: AppColors.error,
            ),
          ),
          content: Text(
            "Are you sure you want to remove this item from the canteen menu?",
            style: GoogleFonts.outfit(color: AppColors.textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteFoodItem(item.id);
              },
              child: const Text(
                "Delete",
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _user?["name"]?.toString().split(" ").first ?? "Student";

    return Scaffold(
      backgroundColor: AppColors.background,
      endDrawer: Sidebar(navigate: widget.navigate),
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              color: AppColors.deepGreen,
              onRefresh: _fetchFoodItems,
              child: CustomScrollView(
                slivers: [
                  // Header & TopBar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TopBar(),
                          const SizedBox(height: 16),

                          // Student Greeting
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Hey, $firstName! 👋",
                                      style: GoogleFonts.outfit(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "What are you craving between classes today?",
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lightMint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 14,
                                      color: AppColors.deepGreen,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Main Canteen",
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Search Bar
                          CustomInput(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() => _searchText = val.trim());
                            },
                            prefixIcon: Icons.search_rounded,
                            hintText: "Search dishes, meals, or snacks...",
                            borderRadius: 16,
                            suffixIcon: _searchText.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchText = "");
                                    },
                                  )
                                : null,
                          ),
                          const SizedBox(height: 14),

                          // Chef Add Item Button
                          if (_isStaff) ...[
                            FilledButton.icon(
                              onPressed: () async {
                                final newItem = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const NewFoodItemScreen(),
                                  ),
                                );
                                if (newItem != null && newItem is GetAllFoodItemsModel) {
                                  setState(() {
                                    _allFoodItems.insert(0, newItem);
                                  });
                                }
                              },
                              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                              label: const Text("Add New Food Item"),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.deepGreen,
                                foregroundColor: AppColors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // ACTIVE ORDER CARD (Dynamic from OrderService)
                          ListenableBuilder(
                            listenable: _orderService,
                            builder: (context, _) {
                              final activeOrder = _orderService.activeOrder;
                              if (activeOrder == null) return const SizedBox.shrink();

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LiveOrderStatusScreen(
                                          order: activeOrder,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.darkGreen, AppColors.deepGreen],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.deepGreen.withValues(alpha: 0.25),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppColors.white.withValues(alpha: 0.18),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.soup_kitchen_rounded,
                                            color: AppColors.white,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    "ACTIVE ORDER ${activeOrder.id}",
                                                    style: GoogleFonts.outfit(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.lightMint,
                                                      letterSpacing: 0.8,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 1,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.orange,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      activeOrder.token,
                                                      style: GoogleFonts.outfit(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w800,
                                                        color: AppColors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                activeOrder.status.label,
                                                style: GoogleFonts.outfit(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.white,
                                                ),
                                              ),
                                              Text(
                                                "Tap to open live queue tracker",
                                                style: GoogleFonts.outfit(
                                                  fontSize: 12,
                                                  color: AppColors.lightMint.withValues(alpha: 0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          color: AppColors.white,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Category Shortcuts
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _categories.map((cat) {
                                final isSelected = _selectedCategory == cat["text"];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      if (selected) {
                                        setState(() => _selectedCategory = cat["text"]);
                                      }
                                    },
                                    avatar: Icon(
                                      cat["icon"] as IconData,
                                      size: 16,
                                      color: isSelected
                                          ? AppColors.white
                                          : AppColors.deepGreen,
                                    ),
                                    label: Text(cat["text"]),
                                    labelStyle: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.white
                                          : AppColors.textPrimary,
                                    ),
                                    selectedColor: AppColors.deepGreen,
                                    backgroundColor: AppColors.surface,
                                    side: BorderSide(
                                      color: isSelected
                                          ? AppColors.deepGreen
                                          : AppColors.border,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Popular / Menu Section Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedCategory == "All"
                                    ? "Popular Campus Bites"
                                    : "$_selectedCategory Menu",
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              TextButton(
                                onPressed: () => widget.navigate(1),
                                child: Row(
                                  children: [
                                    Text(
                                      "See Full Menu",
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
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ),

                  // Food Items List
                  FutureBuilder<List<GetAllFoodItemsModel>>(
                    future: _foodItemsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          _allFoodItems.isEmpty) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.deepGreen),
                          ),
                        );
                      }

                      if (snapshot.hasError && _allFoodItems.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateWidget(
                            icon: Icons.wifi_off_rounded,
                            title: "Couldn't Load Menu",
                            message: snapshot.error.toString(),
                            buttonText: "Retry",
                            onButtonPressed: _fetchFoodItems,
                          ),
                        );
                      }

                      final items = _allFoodItems.where((food) {
                        final matchesCategory = _selectedCategory == "All" ||
                            food.category.toLowerCase() ==
                                _selectedCategory.toLowerCase();
                        final matchesSearch = _searchText.isEmpty ||
                            food.name
                                .toLowerCase()
                                .contains(_searchText.toLowerCase()) ||
                            food.description
                                .toLowerCase()
                                .contains(_searchText.toLowerCase());
                        return matchesCategory && matchesSearch;
                      }).toList();

                      if (items.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateWidget(
                            icon: Icons.search_off_rounded,
                            title: "No Dishes Found",
                            message: "Try searching for a different dish or category filter.",
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final food = items[index];
                              return FoodCard(
                                item: food,
                                isStaff: _isStaff,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FoodDetailsScreen(item: food),
                                    ),
                                  );
                                },
                                onEdit: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (context) => UpdateFoodItem(
                                      id: food.id,
                                      imageUrl: food.imageUrl ?? "",
                                      selectedCategory: food.category,
                                      name: food.name,
                                      description: food.description,
                                      price: food.price,
                                      deleteFoodItem: _deleteFoodItem,
                                      foodItems: _allFoodItems,
                                    ),
                                  );
                                },
                                onDelete: () => _confirmDelete(food),
                              );
                            },
                            childCount: items.length,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Animated Floating Cart Bar
            const CartBottomBar(bottomOffset: 0),
          ],
        ),
      ),
    );
  }
}
