import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/features/custom_input.dart';
import 'package:queue_less/models/user_model.dart';
import 'package:queue_less/services/user_services.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:queue_less/widgets/empty_state.dart';

class AllUsersScreen extends StatefulWidget {
  const AllUsersScreen({super.key});

  @override
  State<AllUsersScreen> createState() => _AllUsersScreenState();
}

class _AllUsersScreenState extends State<AllUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final UserServices _userServices = UserServices();

  late Future<List<GetAllUsersModel>> _usersFuture;
  List<GetAllUsersModel> _allUsers = [];
  String _selectedRole = "All";
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchUsers() {
    setState(() {
      _usersFuture = _userServices.featchUsers(context).then((list) {
        _allUsers = list;
        return list;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Canteen User Directory",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search & Filter header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Column(
                children: [
                  CustomInput(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() => _searchText = val.trim());
                    },
                    prefixIcon: Icons.search_rounded,
                    hintText: "Search students by name or roll number...",
                    borderRadius: 14,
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
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ["All", "student", "chief", "administrator"]
                          .map((role) {
                        final isSel = _selectedRole.toLowerCase() == role.toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected: isSel,
                            label: Text(
                              role == "All"
                                  ? "All Users"
                                  : role[0].toUpperCase() + role.substring(1),
                            ),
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
                                setState(() => _selectedRole = role);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Users List
            Expanded(
              child: FutureBuilder<List<GetAllUsersModel>>(
                future: _usersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _allUsers.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.deepGreen),
                    );
                  }

                  if (snapshot.hasError && _allUsers.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.error_outline_rounded,
                      title: "Couldn't Load Users",
                      message: snapshot.error.toString(),
                      buttonText: "Retry",
                      onButtonPressed: _fetchUsers,
                    );
                  }

                  final filtered = _allUsers.where((u) {
                    final matchesRole = _selectedRole == "All" ||
                        u.role.toLowerCase() == _selectedRole.toLowerCase();
                    final matchesSearch = _searchText.isEmpty ||
                        u.name.toLowerCase().contains(_searchText.toLowerCase()) ||
                        u.rollNo.toLowerCase().contains(_searchText.toLowerCase()) ||
                        u.email.toLowerCase().contains(_searchText.toLowerCase());
                    return matchesRole && matchesSearch;
                  }).toList();

                  if (filtered.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.person_search_rounded,
                      title: "No Users Found",
                      message: "No registered accounts match your filter criteria.",
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final user = filtered[index];
                      final initial =
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : "U";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: AppColors.lightMint,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.emerald.withValues(alpha: 0.3),
                                ),
                              ),
                              child: (user.profileImage != null &&
                                      user.profileImage.toString().isNotEmpty)
                                  ? ClipOval(
                                      child: Image.network(
                                        user.profileImage.toString(),
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Center(
                                          child: Text(
                                            initial,
                                            style: GoogleFonts.outfit(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.deepGreen,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        initial,
                                        style: GoogleFonts.outfit(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          user.name,
                                          style: GoogleFonts.outfit(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: user.role.toLowerCase() == "chief"
                                              ? AppColors.orangeLight
                                              : (user.role.toLowerCase() == "administrator"
                                                  ? AppColors.lightMint
                                                  : AppColors.surfaceVariant),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          user.role.toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: user.role.toLowerCase() == "chief"
                                                ? AppColors.orangeDark
                                                : (user.role.toLowerCase() == "administrator"
                                                    ? AppColors.deepGreen
                                                    : AppColors.textSecondary),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${user.email} • ID: ${user.rollNo}",
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (user.course.isNotEmpty || user.university.isNotEmpty)
                                    Text(
                                      "${user.course} - ${user.university}",
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
