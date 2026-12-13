import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/controllers/books_controller.dart';
import 'package:booknest_exam/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel? book;

  const BookDetailScreen({super.key, this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  static const Color _textColor = Color(0xFF20202A);
  static const Color _borderColor = Color(0xFFE8E6ED);
  static const Color _coverColor = Color(0xFF1A473F);
  static const Color _starColor = Color(0xFFFFB547);

  late final BooksController _booksController;
  BookModel? _initialBook;
  late final RxBool _localIsFavorite;

  @override
  void initState() {
    super.initState();

    _booksController = Get.isRegistered<BooksController>()
        ? Get.find<BooksController>()
        : Get.put(BooksController());

    final arg = widget.book ?? Get.arguments;
    _initialBook = arg is BookModel ? arg : null;
    _localIsFavorite = (_initialBook?.isFavorite ?? false).obs;
  }

  BookModel _resolveBook(BookModel base) {
    final liveIndex = _booksController.books.indexWhere(
      (item) => item.id == base.id,
    );
    if (liveIndex != -1) {
      return _booksController.books[liveIndex];
    }

    final favIndex = _booksController.favoriteBooks.indexWhere(
      (item) => item.id == base.id,
    );
    if (favIndex != -1) {
      return _booksController.favoriteBooks[favIndex];
    }

    return base.copyWith(isFavorite: _localIsFavorite.value);
  }

  Future<void> _onToggleFavorite(BookModel currentBook) async {
    final updated = await _booksController.toggleFavorite(currentBook);
    if (updated != null) {
      _localIsFavorite.value = updated;
    }
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(
              side: BorderSide(color: _borderColor),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  PhosphorIconsBold.arrowLeft,
                  size: 19,
                  color: _textColor,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Book Details',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _textColor,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildFallbackCover() {
    return Container(
      width: 152,
      height: 222,
      color: _coverColor,
      alignment: Alignment.center,
      child: const Icon(
        PhosphorIconsBold.bookOpen,
        color: Colors.white70,
        size: 40,
      ),
    );
  }

  Widget _buildCover(BookModel book) {
    final coverUrl = book.coverImage.trim();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: coverUrl.isEmpty
            ? _buildFallbackCover()
            : Image.network(
                coverUrl,
                width: 152,
                height: 222,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 152,
                    height: 222,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildFallbackCover();
                },
              ),
      ),
    );
  }

  Widget _buildStatItem({
    required Widget value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          value,
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(BookModel book) {
    final ratingText = book.rating > 0 ? book.rating.toStringAsFixed(1) : 'N/A';
    final genreText = book.genre.trim().isNotEmpty ? book.genre.trim() : 'N/A';
    final pagesText = book.totalPages > 0 ? '${book.totalPages}' : 'N/A';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStatItem(
            value: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  PhosphorIconsFill.star,
                  size: 16,
                  color: _starColor,
                ),
                const SizedBox(width: 5),
                Text(
                  ratingText,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _textColor,
                  ),
                ),
              ],
            ),
            label: 'Rating',
          ),
          _buildStatItem(
            value: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                genreText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textColor,
                ),
              ),
            ),
            label: 'Genre',
          ),
          _buildStatItem(
            value: Text(
              pagesText,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _textColor,
              ),
            ),
            label: 'Pages',
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BookModel currentBook) {
    return Obx(() {
      final resolved = _resolveBook(currentBook);
      final isSaved = resolved.isFavorite;
      final isUpdating = _booksController.updatingFavoriteIds.contains(
        resolved.id,
      );

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: isSaved
              ? OutlinedButton(
                  onPressed: isUpdating
                      ? null
                      : () => _onToggleFavorite(resolved),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.brandPrimary,
                    backgroundColor: Colors.white,
                    side: const BorderSide(
                      color: AppColors.brandPrimary,
                      width: 1.4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isUpdating
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandPrimary,
                          ),
                        )
                      : Text(
                          'Remove from Saved',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                )
              : ElevatedButton(
                  onPressed: isUpdating
                      ? null
                      : () => _onToggleFavorite(resolved),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    disabledBackgroundColor: AppColors.brandPrimary.withValues(
                      alpha: 0.7,
                    ),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isUpdating
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Save Book',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
        ),
      );
    });
  }

  Widget _buildUnavailableState(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.menu_book,
                size: 44,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'Book details unavailable',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'The selected book could not be loaded.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(
                  'Go Back',
                  style: GoogleFonts.poppins(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseBook = _initialBook;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: baseBook == null
            ? Column(
                children: [
                  _buildTopBar(context),
                  _buildUnavailableState(context),
                ],
              )
            : Column(
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: Obx(() {
                      final book = _resolveBook(baseBook);
                      final title = book.title.trim().isNotEmpty
                          ? book.title.trim()
                          : 'Untitled Book';
                      final author = book.author.trim().isNotEmpty
                          ? book.author.trim()
                          : 'Unknown Author';
                      final description = book.description.trim().isNotEmpty
                          ? book.description.trim()
                          : 'No description available for this book.';

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildCover(book),
                            const SizedBox(height: 24),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              author,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 22),
                            _buildStatsCard(book),
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Description',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _textColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                description,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  height: 1.6,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  _buildActionButton(baseBook),
                ],
              ),
      ),
    );
  }
}
