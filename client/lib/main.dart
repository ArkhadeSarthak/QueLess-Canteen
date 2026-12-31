import 'package:flutter/material.dart';
import 'package:queue_less/screens/all_users_screen.dart';
import 'package:queue_less/screens/botton_navigation_bar.dart';
import 'package:queue_less/screens/cart_screen.dart';
import 'package:queue_less/screens/checkout_screen.dart';
import 'package:queue_less/screens/login_screen.dart';
import 'package:queue_less/screens/new_food_item_screen.dart';
import 'package:queue_less/screens/sign_up_screen.dart';
import 'package:queue_less/screens/splash_screen.dart';
import 'package:queue_less/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      title: 'QueueLess – Smart Campus Dining',
      theme: AppTheme.lightTheme,
      initialRoute: "/",
      routes: {
        "/": (context) => const SplashScreen(),
        "/login": (context) => const LoginScreen(),
        "/signup": (context) => const SignUpScreen(),
        "/home": (context) => const BottonNavigationBar(),
        "/new-item": (context) => const NewFoodItemScreen(),
        "/all-users": (context) => const AllUsersScreen(),
        "/cart": (context) => const CartScreen(),
        "/checkout": (context) => const CheckoutScreen(),
      },
    );
  }
}
