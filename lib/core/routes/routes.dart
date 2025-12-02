// lib/core/routes/routes.dart
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/main_navigation_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/task/presentation/pages/add_task_page.dart';
import '../../features/folder/presentation/pages/add_folder_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String addTask = '/add-task';
  static const String addFolder = '/add-folder';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(builder: (_) => const MainNavigationPage());
      case addTask:
        return MaterialPageRoute(builder: (_) => const AddTaskPage());
      case addFolder:
        return MaterialPageRoute(builder: (_) => const AddFolderPage());
      // TODO: Add routes for add task and add folder
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
