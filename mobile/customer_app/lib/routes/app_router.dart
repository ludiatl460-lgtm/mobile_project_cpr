import 'package:customer_app/core/storage/token_storage.dart';
import 'package:customer_app/feature/presentation/screen/login_screen.dart';
import 'package:customer_app/feature/presentation/screen/main_screen.dart';
import 'package:customer_app/feature/presentation/screen/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const String login = '/';
  static const String main = "/main";
  static const String register = "/register";
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  redirect: (context, state) async {
    final token = await TokenStorage.getToken();
    final role = await TokenStorage.getRole();

    final hasToken = token != null && token.isNotEmpty;
    final isCustomer = role == "CUSTOMER";
    final canAccessMain = hasToken && isCustomer;

    final location = state.matchedLocation;
    final goingToMain = location == AppRoutes.main;
    final goingToLogin = location == AppRoutes.login;

    // ຍັງບໍ່ມີສິດ ແຕ່ຈະເຂົ້າ /main -> ເຕະກັບໜ້າ login
    if (goingToMain && !canAccessMain) {
      return AppRoutes.login;
    }

    // login ຢູ່ແລ້ວ ແລະ ມີສິດ -> ຂ້າມໜ້າ login ໄປ /main
    if (goingToLogin && canAccessMain) {
      return AppRoutes.main;
    }

    // ນອກນັ້ນໃຫ້ໄປຕາມປົກກະຕິ (ລວມທັງ /register)
    return null;
  },

  routes: [
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.main,
      name: "main",
      builder: (context, state) => const MainScreen(),
    ),
    GoRoute(
      path: AppRoutes.register,
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
  ],

  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('ບໍ່ພົບໜ້າທີ່ທ່ານຕ້ອງການ: ${state.uri}')),
  ),
);