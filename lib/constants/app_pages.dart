import 'package:booknest_exam/constants/app_routes.dart';
import 'package:booknest_exam/views/auth/login_screen.dart';
import 'package:booknest_exam/views/auth/register_screen.dart';
import 'package:booknest_exam/views/book_detail_screen.dart';
import 'package:booknest_exam/views/home_screen.dart';
import 'package:booknest_exam/views/main_screen.dart';
import 'package:booknest_exam/views/splash_screen.dart';
import 'package:get/get.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splashScreen;

  static final List<GetPage> routes = [
    GetPage(
      name: AppRoutes.splashScreen,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.bookDetails,
      page: () => const BookDetailScreen(),
      transition: Transition.fadeIn,
    ),
  ];
}
