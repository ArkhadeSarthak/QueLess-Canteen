import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/services/token_services.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sidebar extends StatefulWidget {
  final Function(int) navigate;
  const Sidebar({super.key, required this.navigate});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  Map<String, dynamic>? user;
  bool _isAdministrator = false;
  bool _isChief = false;

  Future<void> getMe() async {
    final userJson = await getUserJson();
    if (!mounted) return;
    setState(() {
      user = userJson;
      final role = userJson?["role"]?.toString().toLowerCase();
      _isAdministrator = role == "administrator";
      _isChief = role == "chief";
    });
  }

  @override
  void initState() {
    super.initState();
    getMe();
  }

  @override
  Widget build(BuildContext context) {
    final name = user?["name"] ?? "Student";
    final rollNo = user?["roll_no"] ?? "";
    final role = user?["role"] ?? "Student";
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "S";

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            color: AppColors.deepGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.emerald, width: 2),
                        ),
                        child: ClipOval(
                          child: (user?["profile_image"] != null &&
                                  user!["profile_image"].toString().isNotEmpty)
                              ? Image.network(
                                  user!["profile_image"],
                                  height: 52,
                                  width: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildAvatarFallback(initial),
                                )
                              : _buildAvatarFallback(initial),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (rollNo.isNotEmpty)
                              Text(
                                "Roll: $rollNo",
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                children: [
                  _buildNavItem(
                    icon: Icons.person_outline_rounded,
                    title: "My Profile",
                    onTap: () {
                      Navigator.pop(context);
                      widget.navigate(3);
                    },
                  ),
                  _buildNavItem(
                    icon: Icons.restaurant_menu_rounded,
                    title: "Explore Menu",
                    onTap: () {
                      Navigator.pop(context);
                      widget.navigate(1);
                    },
                  ),
                  _buildNavItem(
                    icon: Icons.receipt_long_outlined,
                    title: "Live Orders & History",
                    onTap: () {
                      Navigator.pop(context);
                      widget.navigate(2);
                    },
                  ),
                  if (_isChief || _isAdministrator)
                    _buildNavItem(
                      icon: Icons.add_circle_outline_rounded,
                      title: "Add Food Item",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, "/new-item");
                      },
                    ),
                  if (_isAdministrator)
                    _buildNavItem(
                      icon: Icons.people_outline_rounded,
                      title: "Manage Users",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, "/all-users");
                      },
                    ),
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 12),
                  _buildNavItem(
                    icon: Icons.help_outline_rounded,
                    title: "Canteen Help & Support",
                    onTap: () {
                      Navigator.pop(context);
                      _showHelpSheet(context);
                    },
                  ),
                ],
              ),
            ),

            // Sign Out
            Padding(
              padding: const EdgeInsets.all(20),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove("access_token");
                  await prefs.remove("current_user");
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
                },
                icon: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                label: Text(
                  "Log Out",
                  style: GoogleFonts.outfit(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
                  minimumSize: const Size.fromHeight(46),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.deepGreen, size: 22),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: onTap,
    );
  }

  Widget _buildAvatarFallback(String initial) {
    return Container(
      height: 52,
      width: 52,
      decoration: const BoxDecoration(
        color: AppColors.deepGreen,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.outfit(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.headset_mic_rounded, color: AppColors.deepGreen),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Canteen Support Desk",
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        "Operating 8:00 AM - 6:00 PM",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                "Need assistance with an active order or canteen counter inquiries?",
                style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 18, color: AppColors.deepGreen),
                        const SizedBox(width: 8),
                        Text(
                          "Counter 1: Token Collection & Help Desk",
                          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 18, color: AppColors.deepGreen),
                        const SizedBox(width: 8),
                        Text(
                          "Campus Intercom: Ext 402",
                          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ],
          ),
        );
      },
    );
  }
}
