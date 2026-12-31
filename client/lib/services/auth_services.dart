import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:queue_less/services/token_services.dart';
import 'package:http/http.dart' as http;
import 'package:queue_less/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServices {
  static String baseURL = "https://queueless-canteen-rho.vercel.app/auth";
  // static String baseURL = "http://10.0.2.2:8000/auth";

  Future<void> loginUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseURL/login"),
      headers: {"Content-Type": "application/json; charset=UTF-8"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data["access_token"]);
      final userData = await getCurrentUser();
      await saveUserJson(userData);
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data["message"] ?? "Login successful!",
            style: const TextStyle(color: AppColors.white),
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );

      Navigator.pushReplacementNamed(context, "/home");
    } else {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.statusCode == 401
                ? "Invalid email or password"
                : "Login failed. Please try again.",
            style: const TextStyle(color: AppColors.white),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString("access_token");
    final response = await http.get(
      Uri.parse("$baseURL/me"),
      headers: {
        'Authorization': 'Bearer $token',
        "Content-Type": "application/json; charset=UTF-8",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data;
    }

    if (response.statusCode == 401) {
      throw Exception("Unauthorized: ${response.statusCode}");
    }

    throw Exception("Can't load user: ${response.statusCode}");
  }

  Future<void> createUser({
    required BuildContext context,
    required String name,
    required String email,
    required String rollNo,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseURL/register"),
      headers: {"Content-Type": "application/json; charset=UTF-8"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "roll_no": rollNo,
        "password": password,
      }),
    );

    if (!context.mounted) return;

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Account created successfully",
            style: TextStyle(color: AppColors.white),
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );
      if (context.mounted) {
        loginUser(context: context, email: email, password: password);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Can't create account (Status code: ${response.statusCode})",
            style: const TextStyle(color: AppColors.white),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      throw Exception(
        'Failed to create user (Status Code: ${response.statusCode})',
      );
    }
  }
}
