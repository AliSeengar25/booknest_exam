import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/controllers/auth_controller.dart';
import 'package:booknest_exam/controllers/books_controller.dart';
import 'package:booknest_exam/controllers/main_controller.dart';
import 'package:booknest_exam/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _textColor = Color(0xFF20202A);
  static const Color _savedBgColor = Color(0xFFEFEDFB);
  static const Color _logoutColor = Color(0xFFD94336);

  late final AuthController authController;
  late final BooksController booksController;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();

    authController = Get.find<AuthController>();
    booksController = Get.isRegistered<BooksController>()
        ? Get.find<BooksController>()
        : Get.put(BooksController());

    authController.fetchCurrentUser();
    if (!booksController.hasLoadedFavorites.value) {
      booksController.fetchFavorites();
    }
  }

  Future<void> _refreshProfile() async {
    await Future.wait([
      authController.fetchCurrentUser(),
      booksController.fetchFavorites(refresh: true),
    ]);
  }

  String _getInitials(UserModel user) {
    final cleanName = user.name.trim();
    if (cleanName.isNotEmpty) {
      final parts = cleanName
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .toList();

      if (parts.length >= 2) {
        final first = String.fromCharCode(parts.first.runes.first);
        final last = String.fromCharCode(parts.last.runes.first);
        return '$first$last'.toUpperCase();
      }

      if (parts.isNotEmpty) {
        return String.fromCharCode(parts.first.runes.first).toUpperCase();
      }
    }

    final cleanEmail = user.email.trim();
    if (cleanEmail.isNotEmpty) {
      return String.fromCharCode(cleanEmail.runes.first).toUpperCase();
    }

    return 'U';
  }

  Future<void> _confirmLogout() async {
    if (_isLoggingOut) return;

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Logout',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          content: Text(
            'Are you sure you want to log out of your account?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  color: _logoutColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      await authController.logout();
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  Widget _buildUserHeader(UserModel user) {
    final displayName = user.name.trim().isNotEmpty
        ? user.name.trim()
        : 'BookNest Reader';
    final displayEmail = user.email.trim().isNotEmpty
        ? user.email.trim()
        : 'No email available';

    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.brandPrimary,
            shape: BoxShape.circle,
          ),
          child: Text(
            _getInitials(user),
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          displayEmail,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileLoading() {
    return Skeletonizer(
      enabled: true,
      child: _buildUserHeader(
        const UserModel(
          id: 'loading',
          name: 'Areeba Khan',
          email: 'afternoon.042@example.com',
        ),
      ),
    );
  }

  Widget _buildProfileError(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off,
            size: 40,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            'Could not load profile',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: authController.fetchCurrentUser,
            icon: const Icon(PhosphorIconsBold.arrowClockwise),
            label: const Text('Try again'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.brandPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedBooksCard() {
    return Obx(() {
      final isFirstLoad =
          booksController.isLoadingFavorites.value &&
          !booksController.hasLoadedFavorites.value;
      final savedCount = booksController.favoriteBooks.length;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: Get.isRegistered<MainController>()
                ? () => Get.find<MainController>().switchScreens(1)
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: _savedBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      PhosphorIconsFill.bookmarkSimple,
                      size: 20,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Saved books',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _textColor,
                      ),
                    ),
                  ),
                  if (isFirstLoad)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.brandPrimary,
                      ),
                    )
                  else
                    Text(
                      '$savedCount',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: _isLoggingOut ? null : _confirmLogout,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _logoutColor,
          side: const BorderSide(color: _logoutColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoggingOut
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _logoutColor,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    PhosphorIconsBold.signOut,
                    size: 19,
                    color: _logoutColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Logout',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = authController.currentUser.value;
      final isLoadingProfile =
          authController.isLoadingProfile.value && user == null;
      final profileError = authController.profileErrorMessage.value;

      return RefreshIndicator(
        color: AppColors.brandPrimary,
        backgroundColor: AppColors.backgroundColor,
        onRefresh: _refreshProfile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Text(
              'Profile',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 28),
            if (isLoadingProfile)
              _buildProfileLoading()
            else if (user != null)
              _buildUserHeader(user)
            else if (profileError != null)
              _buildProfileError(profileError)
            else
              _buildUserHeader(
                const UserModel(id: '', name: '', email: ''),
              ),
            const SizedBox(height: 32),
            _buildSavedBooksCard(),
            const SizedBox(height: 20),
            _buildLogoutButton(),
          ],
        ),
      );
    });
  }
}
