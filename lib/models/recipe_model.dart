class Recipe {
  final String id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final String imageUrl;
  final bool isAssetImage;
  final int prepTime;
  final int servings;
  final bool isFavorite;
  final DateTime createdAt;
  final String category; // Tambahkan field category

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.imageUrl,
    this.isAssetImage = false,
    required this.prepTime,
    required this.servings,
    this.isFavorite = false,
    required this.createdAt,
    this.category = 'Makanan', // Default category
  });

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    String? imageUrl,
    bool? isAssetImage,
    int? prepTime,
    int? servings,
    bool? isFavorite,
    DateTime? createdAt,
    String? category,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      isAssetImage: isAssetImage ?? this.isAssetImage,
      prepTime: prepTime ?? this.prepTime,
      servings: servings ?? this.servings,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
    );
  }
}