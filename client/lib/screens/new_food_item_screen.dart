import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/services/food_services.dart';
import 'package:queue_less/theme/app_colors.dart';

class NewFoodItemScreen extends StatefulWidget {
  const NewFoodItemScreen({super.key});

  @override
  State<NewFoodItemScreen> createState() => _NewFoodItemScreenState();
}

class _NewFoodItemScreenState extends State<NewFoodItemScreen> {
  final List<Map<String, dynamic>> _categories = [
    {"icon": Icons.cookie_outlined, "text": "Snacks"},
    {"icon": Icons.lunch_dining_rounded, "text": "Meals"},
    {"icon": Icons.local_cafe_outlined, "text": "Beverages"},
    {"icon": Icons.category_outlined, "text": "Other"},
  ];

  String? _selectedCategory;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  XFile? _selectedImage;
  bool _isUploading = false;
  String? _uploadedImageUrl;

  final ImagePicker _picker = ImagePicker();
  final FoodServices _foodServices = FoodServices();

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

    if (_selectedImage == null) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a dish photo"),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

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
    }
  }

  Future<void> _handleCreateFoodItem() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a food category"),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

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
              content: Text("Image upload failed. Please try again."),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }

      if (!mounted) return;
      final newItem = await _foodServices.createFoodItem(
        context: context,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.tryParse(_priceController.text) ?? 0.0,
        category: _selectedCategory ?? "Snacks",
        imageUrl: _uploadedImageUrl ?? "",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("New food item added to campus canteen!"),
          backgroundColor: AppColors.deepGreen,
        ),
      );

      Navigator.pop(context, newItem);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to create food item: $e"),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Add New Dish",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image Picker Container
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _pickImage(ImageSource.camera);
                                },
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text("Camera"),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _pickImage(ImageSource.gallery);
                                },
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text("Gallery"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(
                              File(_selectedImage!.path),
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  color: AppColors.lightMint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 32,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Upload Food Photo",
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                "Tap to select from camera or gallery",
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // Name
                _buildLabel("Dish / Item Name"),
                CustomInput(
                  controller: _nameController,
                  hintText: "e.g. Masala Dosa, Paneer Wrap",
                  prefixIcon: Icons.restaurant_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Enter dish name" : null,
                ),
                const SizedBox(height: 14),

                // Price
                _buildLabel("Price (₹)"),
                CustomInput(
                  controller: _priceController,
                  hintText: "e.g. 60",
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                  formatter: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Enter dish price" : null,
                ),
                const SizedBox(height: 14),

                // Category Selection
                _buildLabel("Select Category"),
                Wrap(
                  spacing: 8,
                  children: _categories.map((cat) {
                    final isSel = _selectedCategory == cat["text"];
                    return ChoiceChip(
                      selected: isSel,
                      avatar: Icon(
                        cat["icon"] as IconData,
                        size: 16,
                        color: isSel ? AppColors.white : AppColors.deepGreen,
                      ),
                      label: Text(cat["text"]),
                      labelStyle: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSel ? AppColors.white : AppColors.textPrimary,
                      ),
                      selectedColor: AppColors.deepGreen,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: isSel ? AppColors.deepGreen : AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategory = cat["text"]);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Description
                _buildLabel("Description"),
                CustomInput(
                  controller: _descriptionController,
                  hintText: "Brief ingredients, taste, or portion notes...",
                  maxLines: 3,
                  prefixIcon: Icons.description_outlined,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Enter description" : null,
                ),
                const SizedBox(height: 24),

                // Submit button
                ElevatedButton(
                  onPressed: _isUploading ? null : _handleCreateFoodItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepGreen,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isUploading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          "Publish to Canteen Menu",
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
