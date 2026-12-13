import 'dart:async';

import 'package:booknest_exam/constants/app_colors.dart';
import 'package:booknest_exam/constants/app_routes.dart';
import 'package:booknest_exam/controllers/auth_controller.dart';
import 'package:booknest_exam/controllers/books_controller.dart';
import 'package:booknest_exam/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _textColor = Color(0xFF20202A);
  static const Color _borderColor = Color(0xFFE8E6ED);
  static const Color _coverColor = Color(0xFF1A473F);
  static const Color _starColor = Color(0xFFFFB547);
  static const Color _savedBgColor = Color(0xFFEFEDFB);

  late final BooksController controller;
  final TextEditingController searchInputController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  final ScrollController scrollController = ScrollController();
  Timer? searchQueryDebounce;

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<BooksController>()
        ? Get.find<BooksController>()
        : Get.put(BooksController());

    scrollController.addListener(_handleScroll);
    controller.fetchBooks(refresh: true);
  }

  void _handleScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.extentAfter > 180) return;
    controller.fetchNextPage();
  }

  void _onSearchChanged(String value) {
    searchQueryDebounce?.cancel();
    searchQueryDebounce = Timer(
      const Duration(milliseconds: 600),
      () => controller.fetchBooks(
        refresh: true,
        query: value,
      ),
    );
  }

  Future<void> _refreshBooks() async {
    await controller.fetchBooks(
      refresh: true,
      query: searchInputController.text,
    );
  }

  @override
  void dispose() {
    searchQueryDebounce?.cancel();
    searchInputController.dispose();
    searchFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Widget _buildGreeting() {
    return Obx(() {
      final user = Get.find<AuthController>().currentUser.value;
      final name = user?.name.trim();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name == null || name.isEmpty ? 'Hello there' : 'Hello, $name',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: _textColor,
            ),
          ),
          Text(
            'What will you read today?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSearchField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: _borderColor),
    );

    return TextField(
      focusNode: searchFocusNode,
      controller: searchInputController,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => searchFocusNode.unfocus(),
      onChanged: (value) {
        setState(() {});
        _onSearchChanged(value);
      },
      onSubmitted: (value) {
        searchQueryDebounce?.cancel();
        controller.fetchBooks(refresh: true, query: value);
      },
      style: GoogleFonts.poppins(fontSize: 14, color: _textColor),
      decoration: InputDecoration(
        hintText: 'Search by title or author',
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        constraints: const BoxConstraints(minHeight: 50),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        prefixIcon: const Icon(
          PhosphorIconsBold.magnifyingGlass,
          size: 19,
          color: AppColors.textSecondary,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 46),
        suffixIcon: searchInputController.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  searchQueryDebounce?.cancel();
                  searchInputController.clear();
                  searchFocusNode.unfocus();
                  setState(() {});
                  controller.fetchBooks(refresh: true, query: '');
                },
                icon: const Icon(
                  PhosphorIconsBold.x,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildBookCover(BookModel book) {
    if (book.coverImage.isEmpty) {
      return Container(
        width: 66,
        height: 96,
        decoration: BoxDecoration(
          color: _coverColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(
          PhosphorIconsBold.bookOpen,
          color: Colors.white70,
          size: 25,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        book.coverImage,
        width: 66,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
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
        },
      ),
    );
  }

  Widget _buildBookCard(BookModel book) {
    final isSaved = book.isFavorite;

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
                  book.title,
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
                  book.author,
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
                      book.rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _textColor,
                      ),
                    ),
                    if (book.genre.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          book.genre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Obx(() {
            final isUpdating =
                controller.updatingFavoriteIds.contains(book.id);

            return InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: isUpdating
                  ? null
                  : () => controller.toggleFavorite(book),
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSaved ? _savedBgColor : AppColors.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: isUpdating
                    ? SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brandPrimary,
                        ),
                      )
                    : Icon(
                        isSaved
                            ? PhosphorIconsFill.bookmarkSimple
                            : PhosphorIconsBold.bookmarkSimple,
                        size: 20,
                        color: isSaved
                            ? AppColors.brandPrimary
                            : AppColors.textSecondary,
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
      isFavorite: false,
    );

    return Column(
      children: List.generate(
        4,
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
            'Could not load books',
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
            onPressed: () => controller.fetchBooks(
              refresh: true,
              query: searchInputController.text,
            ),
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
    final query = searchInputController.text.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            Icons.menu_book,
            size: 42,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            'No books found',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            query.isEmpty
                ? 'There are no books available right now.'
                : 'No books match "$query". Try another title or author.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (query.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                searchInputController.clear();
                setState(() {});
                controller.fetchBooks(refresh: true, query: '');
              },
              child: Text(
                'Clear search',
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
      final books = controller.books.toList();
      final isInitialLoading = controller.isLoading.value && books.isEmpty;
      final errorMessage = controller.errorMessage.value;

      return RefreshIndicator(
        color: AppColors.brandPrimary,
        backgroundColor: AppColors.backgroundColor,
        onRefresh: _refreshBooks,
        child: ListView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _buildGreeting(),
            const SizedBox(height: 26),
            _buildSearchField(),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discover Books',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _textColor,
                  ),
                ),
                if (!isInitialLoading && books.isNotEmpty)
                  Text(
                    '${controller.totalItems.value} books',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (isInitialLoading)
              _buildLoadingCards()
            else if (books.isEmpty && errorMessage != null)
              _buildErrorSection(errorMessage)
            else if (books.isEmpty)
              _buildEmptySection()
            else ...[
              ...books.map(_buildBookCard),
              if (controller.isLoadingMore.value)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ),
              if (controller.loadMoreErrorMessage.value != null)
                Center(
                  child: TextButton.icon(
                    onPressed: controller.fetchNextPage,
                    icon: const Icon(PhosphorIconsBold.arrowClockwise),
                    label: const Text('Load more'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.brandPrimary,
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
    });
  }
}
