import 'package:booknest_exam/constants/app_api.dart';
import 'package:booknest_exam/controllers/api_controller.dart';
import 'package:booknest_exam/controllers/auth_controller.dart';
import 'package:booknest_exam/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BooksController extends GetxController {
  final ApiController _apiController = Get.find<ApiController>();

  static const int _pageLimit = 10;

  final RxList<BookModel> books = <BookModel>[].obs;
  final RxList<BookModel> favoriteBooks = <BookModel>[].obs;
  final RxList<int> updatingFavoriteIds = <int>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isLoadingFavorites = false.obs;
  final RxBool hasLoadedFavorites = false.obs;
  final RxBool hasNextPage = false.obs;
  final RxInt totalItems = 0.obs;
  final RxnString errorMessage = RxnString();
  final RxnString loadMoreErrorMessage = RxnString();
  final RxnString favoritesErrorMessage = RxnString();

  int _currentPage = 0;
  int _requestVersion = 0;
  int _favoritesRequestVersion = 0;
  String _searchQuery = '';
  String _loadedQuery = '';

  Future<void> fetchBooks({bool refresh = false, String? query}) async {
    if (query != null) {
      _searchQuery = query.trim();
    }

    if (!refresh && (isLoading.value || isLoadingMore.value)) return;
    if (!refresh && !hasNextPage.value) return;

    if (refresh) {
      _requestVersion++;
      if (_searchQuery != _loadedQuery) {
        books.clear();
      }
      _currentPage = 0;
      hasNextPage.value = false;
      errorMessage.value = null;
      loadMoreErrorMessage.value = null;
      isLoading.value = true;
      isLoadingMore.value = false;
    } else {
      isLoadingMore.value = true;
      loadMoreErrorMessage.value = null;
    }

    final requestVersion = _requestVersion;
    final requestedPage = refresh ? 1 : _currentPage + 1;

    try {
      final params = <String, String>{
        'page': requestedPage.toString(),
        'limit': _pageLimit.toString(),
      };

      if (_searchQuery.isNotEmpty) {
        params['search'] = _searchQuery;
      }

      final response = await _apiController.get(
        url: ApiEndpoints.books,
        isSecured: true,
        params: params,
      );

      if (requestVersion != _requestVersion) return;

      if (response.statusCode == 401) {
        await Get.find<AuthController>().logout();
        return;
      }

      if (!response.isSuccess) {
        final message =
            response.message ?? 'Unable to load books. Please try again.';

        if (requestedPage == 1) {
          errorMessage.value = message;
        } else {
          loadMoreErrorMessage.value = message;
        }
        return;
      }

      final result = response.result;
      final rawBooks = result?['books'];

      if (rawBooks is! List) {
        if (requestedPage == 1) {
          errorMessage.value =
              'The server returned an unexpected books format.';
        } else {
          loadMoreErrorMessage.value =
              'The server returned an unexpected books format.';
        }
        return;
      }

      final fetchedBooks = rawBooks
          .whereType<Map>()
          .map((book) => BookModel.fromJson(Map<String, dynamic>.from(book)))
          .toList();

      if (refresh) {
        books.assignAll(fetchedBooks);
      } else {
        books.addAll(fetchedBooks);
      }

      final pagination = result?['pagination'];
      if (pagination is Map) {
        final paginationData = Map<String, dynamic>.from(pagination);
        _currentPage =
            (paginationData['currentPage'] as num?)?.toInt() ?? requestedPage;
        totalItems.value =
            (paginationData['totalItems'] as num?)?.toInt() ?? books.length;
        hasNextPage.value = paginationData['hasNextPage'] == true;
      } else {
        _currentPage = requestedPage;
        totalItems.value = books.length;
        hasNextPage.value = fetchedBooks.length == _pageLimit;
      }

      _loadedQuery = _searchQuery;
      errorMessage.value = null;
      loadMoreErrorMessage.value = null;
    } catch (_) {
      if (requestVersion != _requestVersion) return;

      const message = 'Something went wrong while loading books.';
      if (requestedPage == 1) {
        errorMessage.value = message;
      } else {
        loadMoreErrorMessage.value = message;
      }
    } finally {
      if (requestVersion == _requestVersion) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> fetchNextPage() async {
    await fetchBooks();
  }

  Future<void> fetchFavorites({bool refresh = false}) async {
    if (!refresh && isLoadingFavorites.value) return;

    _favoritesRequestVersion++;
    final requestVersion = _favoritesRequestVersion;

    isLoadingFavorites.value = true;
    favoritesErrorMessage.value = null;

    try {
      final response = await _apiController.get(
        url: ApiEndpoints.favorites,
        isSecured: true,
      );

      if (requestVersion != _favoritesRequestVersion) return;

      if (response.statusCode == 401) {
        await Get.find<AuthController>().logout();
        return;
      }

      if (!response.isSuccess) {
        final message =
            response.message ?? 'Unable to load saved books. Please try again.';
        if (favoriteBooks.isEmpty) {
          favoritesErrorMessage.value = message;
        } else {
          Get.snackbar(
            'Unable to refresh saved books',
            message,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
          );
        }
        return;
      }

      final rawBooks = response.result?['books'];
      if (rawBooks is! List) {
        const message = 'The server returned an unexpected favorites format.';
        if (favoriteBooks.isEmpty) {
          favoritesErrorMessage.value = message;
        } else {
          Get.snackbar(
            'Unable to refresh saved books',
            message,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
          );
        }
        return;
      }

      final fetchedFavorites = rawBooks
          .whereType<Map>()
          .map(
            (book) => BookModel.fromJson(
              Map<String, dynamic>.from(book),
            ).copyWith(isFavorite: true),
          )
          .toList();

      favoriteBooks.assignAll(fetchedFavorites);
      hasLoadedFavorites.value = true;

      final favoriteIds = fetchedFavorites.map((item) => item.id).toSet();
      for (var i = 0; i < books.length; i++) {
        final shouldBeFavorite = favoriteIds.contains(books[i].id);
        if (books[i].isFavorite != shouldBeFavorite) {
          books[i] = books[i].copyWith(isFavorite: shouldBeFavorite);
        }
      }

      favoritesErrorMessage.value = null;
    } catch (_) {
      if (requestVersion != _favoritesRequestVersion) return;

      const message = 'Something went wrong while loading saved books.';
      if (favoriteBooks.isEmpty) {
        favoritesErrorMessage.value = message;
      } else {
        Get.snackbar(
          'Unable to refresh saved books',
          message,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } finally {
      if (requestVersion == _favoritesRequestVersion) {
        isLoadingFavorites.value = false;
      }
    }
  }

  Future<bool?> toggleFavorite(BookModel book) async {
    if (book.id <= 0) {
      Get.snackbar(
        'Unable to update favorite',
        'Invalid book ID.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return null;
    }

    if (updatingFavoriteIds.contains(book.id)) return null;

    updatingFavoriteIds.add(book.id);

    try {
      final wasFavorite = book.isFavorite;
      final response = wasFavorite
          ? await _apiController.delete(
              url: ApiEndpoints.favoriteById(book.id),
              isSecured: true,
            )
          : await _apiController.post(
              url: ApiEndpoints.favorites,
              isSecured: true,
              body: {'bookId': book.id},
            );

      if (response.statusCode == 401) {
        await Get.find<AuthController>().logout();
        return null;
      }

      if (!response.isSuccess) {
        // Keep client state aligned with the server on already-saved or already-removed responses.
        if (!wasFavorite && response.statusCode == 409) {
          _syncBookFavoriteState(book.id, true, book: book);
          return true;
        }
        if (wasFavorite && response.statusCode == 404) {
          _syncBookFavoriteState(book.id, false, book: book);
          return false;
        }

        Get.snackbar(
          'Unable to update favorite',
          response.message ?? 'Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        return null;
      }

      final updatedFavorite =
          response.result?['isFavorite'] as bool? ?? !wasFavorite;
      _syncBookFavoriteState(book.id, updatedFavorite, book: book);
      return updatedFavorite;
    } catch (_) {
      Get.snackbar(
        'Unable to update favorite',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return null;
    } finally {
      updatingFavoriteIds.remove(book.id);
    }
  }

  void _syncBookFavoriteState(int bookId, bool isFavorite, {BookModel? book}) {
    final index = books.indexWhere((item) => item.id == bookId);
    if (index != -1) {
      books[index] = books[index].copyWith(isFavorite: isFavorite);
    }

    if (isFavorite) {
      final favIndex = favoriteBooks.indexWhere((item) => item.id == bookId);
      if (favIndex != -1) {
        favoriteBooks[favIndex] = favoriteBooks[favIndex].copyWith(
          isFavorite: true,
        );
      } else {
        final sourceBook = index != -1 ? books[index] : book;
        if (sourceBook != null) {
          favoriteBooks.insert(0, sourceBook.copyWith(isFavorite: true));
        }
      }
    } else {
      favoriteBooks.removeWhere((item) => item.id == bookId);
    }
  }
}
