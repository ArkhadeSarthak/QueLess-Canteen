import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/services/order_service.dart';
import 'package:queue_less/services/token_services.dart';
import 'package:queue_less/services/user_services.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserServices _userServices = UserServices();
  final ImagePicker _picker = ImagePicker();

  Map<String, dynamic>? _user;
  bool _isEditing = false;
  bool _isUploading = false;
  bool _isChangingPassword = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rollNoController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  final TextEditingController _universityController = TextEditingController();

  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  XFile? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollNoController.dispose();
    _courseController.dispose();
    _universityController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final userJson = await getUserJson();
    if (!mounted) return;
    setState(() {
      _user = userJson;
      _nameController.text = userJson?["name"] ?? "";
      _rollNoController.text = userJson?["roll_no"] ?? "";
      _universityController.text = userJson?["university"] ?? "";
      _courseController.text = userJson?["course"] ?? "";
    });
  }

  Future<void> _logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log Out?"),
        content: const Text("Are you sure you want to log out of QueueLess?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Log Out", style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("access_token");
    await prefs.remove("current_user");

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    setState(() => _selectedImage = image);
    await _uploadProfileImage();
  }

  Future<void> _uploadProfileImage() async {
    if (_selectedImage == null) return;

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
      final url = Uri.parse("https://queueless-canteen-rho.vercel.app/images/upload");
      final request = http.MultipartRequest("POST", url);
      request.files.add(
        await http.MultipartFile.fromPath("file", _selectedImage!.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final imageUrl = data["image_url"];

        if (!mounted) return;
        await _userServices.updateProfileImage(
          context: context,
          id: _user?["id"],
          imageUrl: imageUrl,
        );

        if (!mounted) return;
        setState(() {
          _user?["profile_image"] = imageUrl;
          _selectedImage = null;
        });

        if (_user != null) {
          await saveUserJson(_user!);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile picture updated!"),
            backgroundColor: AppColors.deepGreen,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload failed: ${response.statusCode}"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error uploading image: $e"),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveProfileChanges() async {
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
      if (!mounted) return;
      await _userServices.updateUser(
        context: context,
        id: _user?["id"] ?? "",
        name: _nameController.text.trim(),
        rollNo: _rollNoController.text.trim(),
        university: _universityController.text.trim(),
        course: _courseController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _user?["name"] = _nameController.text.trim();
        _user?["roll_no"] = _rollNoController.text.trim();
        _user?["university"] = _universityController.text.trim();
        _user?["course"] = _courseController.text.trim();
        _isEditing = false;
      });

      if (_user != null) {
        await saveUserJson(_user!);
      }
    } catch (_) {
      // Handled in service
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("New passwords do not match"),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      if (!mounted) return;
      final success = await _userServices.changePassword(
        context: context,
        id: _user?["id"] ?? "",
        oldPassword: _oldPasswordController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        setState(() {
          _isChangingPassword = false;
          _oldPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Update Profile Photo",
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text("Camera"),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text("Gallery"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _user?["name"] ?? "Student User";
    final rollNo = _user?["roll_no"] ?? "";
    final role = _user?["role"] ?? "Student";
    final email = _user?["email"] ?? "";
    final university = _user?["university"] ?? "Campus Canteen Network";
    final course = _user?["course"] ?? "Undergraduate";
    final profileImage = _user?["profile_image"];
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "S";

    final totalOrdersCount = OrderService().allOrders.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Student Profile",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: "Log Out",
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: _logOut,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 50),
        children: [
          // Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.emerald, width: 2.5),
                      ),
                      child: ClipOval(
                        child: _selectedImage != null
                            ? Image.file(
                                File(_selectedImage!.path),
                                height: 86,
                                width: 86,
                                fit: BoxFit.cover,
                              )
                            : (profileImage != null && profileImage.toString().isNotEmpty)
                                ? Image.network(
                                    profileImage,
                                    height: 86,
                                    width: 86,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        _buildAvatarFallback(initial),
                                  )
                                : _buildAvatarFallback(initial),
                      ),
                    ),
                    GestureDetector(
                      onTap: _showImagePickerModal,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.deepGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isUploading) ...[
                  const SizedBox(height: 12),
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepGreen,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  name,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.lightMint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        role.toString().toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepGreen,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    if (rollNo.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Roll: $rollNo",
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Canteen Stats Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  Icons.receipt_long_rounded,
                  "$totalOrdersCount",
                  "Total Orders",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  Icons.electric_bolt_rounded,
                  "Active",
                  "Queue Status",
                  iconColor: AppColors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  Icons.verified_rounded,
                  "Verified",
                  "Campus ID",
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Edit Profile Section
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Personal & Academic Info",
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isEditing ? Icons.close_rounded : Icons.edit_outlined,
                        color: AppColors.deepGreen,
                      ),
                      onPressed: () {
                        setState(() => _isEditing = !_isEditing);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_isEditing)
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CustomInput(
                          controller: _nameController,
                          hintText: "Full Name",
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? "Name is required" : null,
                        ),
                        const SizedBox(height: 10),
                        CustomInput(
                          controller: _rollNoController,
                          hintText: "Roll Number / Student ID",
                          prefixIcon: Icons.badge_outlined,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? "Roll number is required" : null,
                        ),
                        const SizedBox(height: 10),
                        CustomInput(
                          controller: _universityController,
                          hintText: "University / Campus",
                          prefixIcon: Icons.school_outlined,
                        ),
                        const SizedBox(height: 10),
                        CustomInput(
                          controller: _courseController,
                          hintText: "Course / Branch",
                          prefixIcon: Icons.menu_book_outlined,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _saveProfileChanges,
                          child: const Text("Save Changes"),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      _buildInfoTile(Icons.school_outlined, "University", university),
                      const Divider(height: 16, color: AppColors.border),
                      _buildInfoTile(Icons.menu_book_outlined, "Course", course),
                      const Divider(height: 16, color: AppColors.border),
                      _buildInfoTile(Icons.badge_outlined, "Student Roll No", rollNo.isNotEmpty ? rollNo : "Not provided"),
                      const Divider(height: 16, color: AppColors.border),
                      _buildInfoTile(Icons.email_outlined, "Email Address", email),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Security & Password Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Security & Password",
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _isChangingPassword = !_isChangingPassword);
                      },
                      child: Text(
                        _isChangingPassword ? "Cancel" : "Change",
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isChangingPassword) ...[
                  const SizedBox(height: 10),
                  Form(
                    key: _passwordFormKey,
                    child: Column(
                      children: [
                        CustomInput(
                          controller: _oldPasswordController,
                          hintText: "Current Password",
                          prefixIcon: Icons.lock_outline_rounded,
                          obsecure: _obscureOld,
                          suffixIcon: IconButton(
                            icon: Icon(_obscureOld ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _obscureOld = !_obscureOld),
                          ),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? "Enter current password" : null,
                        ),
                        const SizedBox(height: 10),
                        CustomInput(
                          controller: _newPasswordController,
                          hintText: "New Password (min 6 chars)",
                          prefixIcon: Icons.lock_reset_rounded,
                          obsecure: _obscureNew,
                          suffixIcon: IconButton(
                            icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _obscureNew = !_obscureNew),
                          ),
                          validator: (v) =>
                              (v == null || v.length < 6) ? "Must be at least 6 characters" : null,
                        ),
                        const SizedBox(height: 10),
                        CustomInput(
                          controller: _confirmPasswordController,
                          hintText: "Confirm New Password",
                          prefixIcon: Icons.lock_reset_rounded,
                          obsecure: _obscureConfirm,
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                          validator: (v) =>
                              (v != _newPasswordController.text) ? "Passwords do not match" : null,
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _changePassword,
                          child: const Text("Update Password"),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Log Out Button
          OutlinedButton.icon(
            onPressed: _logOut,
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: Text(
              "Log Out from QueueLess",
              style: GoogleFonts.outfit(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String value,
    String label, {
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor ?? AppColors.deepGreen),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.deepGreen),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatarFallback(String initial) {
    return Container(
      height: 86,
      width: 86,
      color: AppColors.deepGreen,
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.outfit(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
      ),
    );
  }
}
