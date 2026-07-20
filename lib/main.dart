import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/landing_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const BigShopApp());
}

class BigShopApp extends StatelessWidget {
  const BigShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(apiService)),
        ChangeNotifierProvider(create: (_) => ProductProvider(apiService)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BigShop',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)).copyWith(
                secondary: Colors.orange.shade700,
                tertiary: Colors.orange.shade700,
                surface: Colors.white,
              ),
          scaffoldBackgroundColor: const Color(0xFFF2F4F8),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LandingScreen(),
          '/admin': (context) => const AdminLoginScreen(),
        },
      ),
    );
  }
}
