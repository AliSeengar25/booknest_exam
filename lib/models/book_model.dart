class BookModel {
  final int id;
  final String title;
  final String author;
  final String description;
  final String coverImage;
  final String genre;
  final double rating;
  final int totalPages;
  final bool isFavorite;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverImage,
    required this.genre,
    required this.rating,
    required this.totalPages,
    required this.isFavorite,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      coverImage: json['coverImage']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      isFavorite: json['isFavorite'] == true,
    );
  }

  BookModel copyWith({bool? isFavorite}) {
    return BookModel(
      id: id,
      title: title,
      author: author,
      description: description,
      coverImage: coverImage,
      genre: genre,
      rating: rating,
      totalPages: totalPages,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
