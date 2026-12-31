import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/models/food_items_model.dart';
import 'package:queue_less/services/food_services.dart';
import 'package:queue_less/theme/app_colors.dart';

class UpdateFoodItem extends StatefulWidget {
  final int id;
  final String imageUrl;
  final String selectedCategory;
  final String name;
  final String description;
  final double price;
  final Function deleteFoodItem;
  final List<GetAllFoodItemsModel> foodItems;

  const UpdateFoodItem({
    super.key,
    required this.id,
    required this.imageUrl,
    required this.selectedCategory,
    required this.name,
    required this.description,
    required this.price,
    required this.deleteFoodItem,
    required this.foodItems,
  });

  @override
  State<UpdateFoodItem> createState() => _UpdateFoodItemState();
}

class _UpdateFoodItemState extends State<UpdateFoodItem> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FoodServices _foodServices = FoodServices();
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _categories = [
    {"icon": Icons.cookie_outlined, "text": "Snacks"},
    {"icon": Icons.lunch_dining, "text": "Meals"},
    {"icon": Icons.local_cafe_outlined, "text": "Beverages"},
    {"icon": Icons.category_outlined, "text": "Other"},
  ];

  String? _selectedCategory;
  XFile? _selectedImage;
  String? _uploadedImageUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _nameController.text = widget.name;
    _descriptionController.text = widget.description;
    _priceController.text = widget.price.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    setState(() => _selectedImage = image);
  }

  Future<bool> _uploadImage() async {
    if (!await InternetConnection().hasInternetAccess) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No internet connection"),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

    if (_selectedImage == null) return false;

    setState(() => _isUploading = true);

    try {
      final url = Uri.parse("https://queueless-canteen-rho.vercel.app/images/upload");
      final request = http.MultipartRequest("POST", url);
      request.files.add(
        await http.MultipartFile.fromPath("file", _selectedImage!.path),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (!mounted) return false;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _uploadedImageUrl = data["image_url"];
        });
        return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    if (!await InternetConnection().hasInternetAccess) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No internet connection"),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      if (_selectedImage != null) {
        final uploaded = await _uploadImage();
        if (!uploaded) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to upload new image"),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }

      final updated = await _foodServices.updateFoodItem(
        id: widget.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.tryParse(_priceController.text) ?? 0.0,
        category: _selectedCategory ?? "Snacks",
        imageUrl: _uploadedImageUrl ?? widget.imageUrl,
      );

      if (!mounted) return;

      final index = widget.foodItems.indexWhere((i) => i.id == widget.id);
      if (index != -1) {
        widget.foodItems[index] = updated;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Food item updated successfully"),
          backgroundColor: AppColors.deepGreen,
        ),
      );

      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Edit Food Item",
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Name
                CustomInput(
                  controller: _nameController,
                  hintText: "Dish Name",
                  prefixIcon: Icons.restaurant_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Name is required" : null,
                ),
                const SizedBox(height: 10),

                // Price
                CustomInput(
                  controller: _priceController,
                  hintText: "Price (₹)",
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                  formatter: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Price is required" : null,
                ),
                const SizedBox(height: 10),

                // Category selection
                Wrap(
                  spacing: 8,
                  children: _categories.map((c) {
                    final isSel = _selectedCategory == c["text"];
                    return ChoiceChip(
                      selected: isSel,
                      label: Text(c["text"]),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategory = c["text"]);
                        }
                      },
                      selectedColor: AppColors.deepGreen,
                      labelStyle: TextStyle(
                        color: isSel ? AppColors.white : AppColors.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),

                // Description
                CustomInput(
                  controller: _descriptionController,
                  hintText: "Short Description",
                  maxLines: 2,
                  prefixIcon: Icons.description_outlined,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Description is required" : null,
                ),
                const SizedBox(height: 14),

                // Image preview & change
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 50,
                        height: 50,
                        color: AppColors.surfaceVariant,
                        child: _selectedImage != null
                            ? Image.file(
                                File(_selectedImage!.path),
                                fit: BoxFit.cover,
                              )
                            : (widget.imageUrl.isNotEmpty
                                ? Image.network(
                                    widget.imageUrl,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.fastfood, color: AppColors.emerald)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: const Text("Change Photo"),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _isUploading ? null : _handleUpdate,
                  child: _isUploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text("Save Changes"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
