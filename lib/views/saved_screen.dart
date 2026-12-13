import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/constants/app_routes.dart';
import 'package:booknest_exam/controllers/books_controller.dart';
import 'package:booknest_exam/controllers/main_controller.dart';
import 'package:booknest_exam/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const Color _textColor = Color(0xFF20202A);
  static const Color _coverColor = Color(0xFF1A473F);
  static const Color _starColor = Color(0xFFFFB547);
  static const Color _savedBgColor = Color(0xFFEFEDFB);

  late final BooksController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<BooksController>()
        ? Get.find<BooksController>()
        : Get.put(BooksController());

    controller.fetchFavorites(refresh: true);
  }

  Future<void> _refreshFavorites() async {
    await controller.fetchFavorites(refresh: true);
  }

  Widget _buildHeader({
    required int count,
    required bool isInitialLoading,
    required bool hasError,
  }) {
    final subtitle = isInitialLoading
        ? 'Loading saved books...'
        : hasError
        ? 'Unable to fetch saved books'
        : '$count saved ${count == 1 ? 'book' : 'books'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saved Books',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.35,
            color: _textColor,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackCover() {
    return Container(
      width: 66,
      height: 96,
      color: _coverColor,
      alignment: Alignment.center,
      child: const Icon(
        PhosphorIconsBold.bookOpen,
        color: Colors.white70,
        size: 25,
      ),
    );
  }

  Widget _buildBookCover(BookModel book) {
    final coverUrl = book.coverImage.trim();

    if (coverUrl.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: _buildFallbackCover(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        coverUrl,
        width: 66,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackCover();
        },
      ),
    );
  }

  Widget _buildBookCard(BookModel book) {
    final title = book.title.trim().isNotEmpty
        ? book.title.trim()
        : 'Untitled Book';
    final author = book.author.trim().isNotEmpty
        ? book.author.trim()
        : 'Unknown Author';
    final ratingText = book.rating > 0 ? book.rating.toStringAsFixed(1) : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          onTap: book.id <= 0
              ? null
              : () => Get.toNamed(AppRoutes.bookDetails, arguments: book),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildBookCover(book),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            PhosphorIconsFill.star,
                            size: 15,
                            color: _starColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            ratingText,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _textColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Obx(() {
                  final isUpdating = controller.updatingFavoriteIds.contains(
                    book.id,
                  );

                  return InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: isUpdating
                        ? null
                        : () => controller.toggleFavorite(book),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: _savedBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: isUpdating
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.brandPrimary,
                              ),
                            )
                          : const Icon(
                              PhosphorIconsFill.bookmarkSimple,
                              size: 20,
                              color: AppColors.brandPrimary,
                            ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingCards() {
    const placeholderBook = BookModel(
      id: 0,
      title: 'The Silent Forest',
      author: 'Daniel Brooks',
      description: '',
      coverImage: '',
      genre: 'Mystery',
      rating: 4.7,
      totalPages: 320,
      isFavorite: true,
    );

    return Column(
      children: List.generate(
        3,
        (index) => Skeletonizer(
          enabled: true,
          child: _buildBookCard(placeholderBook),
        ),
      ),
    );
  }

  Widget _buildErrorSection(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off,
            size: 42,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            'Could not load saved books',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _refreshFavorites,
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

  Widget _buildEmptySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            PhosphorIconsBold.bookmarkSimple,
            size: 42,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            'No saved books yet',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Save books from Home or Book Details to find them here later.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (Get.isRegistered<MainController>()) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => Get.find<MainController>().switchScreens(0),
              child: Text(
                'Browse Books',
                style: GoogleFonts.poppins(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final books = controller.favoriteBooks.toList();
      final isInitialLoading =
          controller.isLoadingFavorites.value && books.isEmpty;
      final errorMessage = controller.favoritesErrorMessage.value;
      final hasError = books.isEmpty && errorMessage != null;

      return RefreshIndicator(
        color: AppColors.brandPrimary,
        backgroundColor: AppColors.backgroundColor,
        onRefresh: _refreshFavorites,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _buildHeader(
              count: books.length,
              isInitialLoading: isInitialLoading,
              hasError: hasError,
            ),
            const SizedBox(height: 24),
            if (isInitialLoading)
              _buildLoadingCards()
            else if (hasError)
              _buildErrorSection(errorMessage)
            else if (books.isEmpty)
              _buildEmptySection()
            else
              ...books.map(_buildBookCard),
          ],
        ),
      );
    });
  }
}
