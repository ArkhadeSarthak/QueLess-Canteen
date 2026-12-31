import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/features/sidebar.dart';
import 'package:queue_less/features/top_bar.dart';
import 'package:queue_less/features/update_food_item.dart';
import 'package:queue_less/models/food_items_model.dart';
import 'package:queue_less/screens/food_details_screen.dart';
import 'package:queue_less/services/food_services.dart';
import 'package:queue_less/services/token_services.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:queue_less/widgets/cart_bottom_bar.dart';
import 'package:queue_less/widgets/empty_state.dart';
import 'package:queue_less/widgets/food_card.dart';

class MenuScreen extends StatefulWidget {
  final Function(int) navigate;
  const MenuScreen({super.key, required this.navigate});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FoodServices _foodServices = FoodServices();

  late Future<List<GetAllFoodItemsModel>> _foodItemsFuture;
  List<GetAllFoodItemsModel> _allFoodItems = [];

  final List<Map<String, dynamic>> _categories = [
    {"icon": Icons.restaurant_rounded, "text": "All", "label": "All Dishes"},
    {"icon": Icons.cookie_outlined, "text": "Snacks", "label": "Snack Corner"},
    {"icon": Icons.lunch_dining_rounded, "text": "Meals", "label": "Hot Meals"},
    {"icon": Icons.local_cafe_outlined, "text": "Beverages", "label": "Drinks & Shakes"},
  ];

  String _selectedCategory = "All";
  String _searchText = "";
  bool _isStaff = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchFoodItems();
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
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TopBar(),
                          const SizedBox(height: 18),

                          // Header & Live Rush Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "CAMPUS FOOD COURT",
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: AppColors.deepGreen,
                                    ),
                                  ),
                                  Text(
                                    "Explore Menu",
                                    style: GoogleFonts.outfit(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lightMint,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.emerald.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.deepGreen,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Rush: Normal (~8m)",
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Search input
                          CustomInput(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() => _searchText = val.trim());
                            },
                            prefixIcon: Icons.search_rounded,
                            hintText: "Search in canteen menu...",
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
                          const SizedBox(height: 12),

                          // Category filter pills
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
                                    label: Text(cat["label"] as String),
                                    labelStyle: GoogleFonts.outfit(
                                      fontSize: 13,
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
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // Menu Items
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
                            title: "Failed to Fetch Menu",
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
                            title: "No Matching Items",
                            message: "We couldn't find any dishes matching '$_searchText' in $_selectedCategory.",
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

            // Animated Cart Bottom Bar
            const CartBottomBar(bottomOffset: 0),
          ],
        ),
      ),
    );
  }
}
