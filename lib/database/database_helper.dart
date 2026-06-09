import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/recipe_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'recipes.db');

    return await openDatabase(
      path,
      version: 3, // Update version ke 3
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('========== CREATING DATABASE ==========');
    
    await db.execute('''
      CREATE TABLE recipes(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        ingredients TEXT NOT NULL,
        steps TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        isAssetImage INTEGER NOT NULL,
        prepTime INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        isFavorite INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Makanan'
      )
    ''');
    
    print('✅ Table "recipes" created with category column');
    print('========== DATABASE CREATED ==========');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('========== UPGRADING DATABASE ==========');
    print('Old version: $oldVersion, New version: $newVersion');
    
    if (oldVersion < 2) {
      // Tambah kolom category untuk versi 1 ke 2
      try {
        await db.execute('ALTER TABLE recipes ADD COLUMN category TEXT DEFAULT "Makanan"');
        print('✅ Added category column');
      } catch (e) {
        print('⚠️ Error adding category column: $e');
      }
    }
    
    if (oldVersion < 3) {
      // Update existing recipes dengan default category
      try {
        await db.execute('UPDATE recipes SET category = "Makanan" WHERE category IS NULL');
        print('✅ Updated existing recipes with default category');
      } catch (e) {
        print('⚠️ Error updating categories: $e');
      }
    }
    
    print('========== DATABASE UPGRADED ==========');
  }

  // Insert recipe
  Future<void> insertRecipe(Recipe recipe) async {
    final db = await database;
    await db.insert(
      'recipes',
      {
        'id': recipe.id,
        'title': recipe.title,
        'description': recipe.description,
        'ingredients': recipe.ingredients.join(','),
        'steps': recipe.steps.join(','),
        'imageUrl': recipe.imageUrl,
        'isAssetImage': recipe.isAssetImage ? 1 : 0,
        'prepTime': recipe.prepTime,
        'servings': recipe.servings,
        'isFavorite': recipe.isFavorite ? 1 : 0,
        'createdAt': recipe.createdAt.toIso8601String(),
        'category': recipe.category,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all recipes
  Future<List<Recipe>> getAllRecipes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      orderBy: 'createdAt DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Recipe(
        id: maps[i]['id'],
        title: maps[i]['title'],
        description: maps[i]['description'],
        ingredients: (maps[i]['ingredients'] as String).split(','),
        steps: (maps[i]['steps'] as String).split(','),
        imageUrl: maps[i]['imageUrl'],
        isAssetImage: maps[i]['isAssetImage'] == 1,
        prepTime: maps[i]['prepTime'],
        servings: maps[i]['servings'],
        isFavorite: maps[i]['isFavorite'] == 1,
        createdAt: DateTime.parse(maps[i]['createdAt']),
        category: maps[i]['category'] ?? 'Makanan',
      );
    });
  }

  // Search recipes by title or description
  Future<List<Recipe>> searchRecipes(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'createdAt DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Recipe(
        id: maps[i]['id'],
        title: maps[i]['title'],
        description: maps[i]['description'],
        ingredients: (maps[i]['ingredients'] as String).split(','),
        steps: (maps[i]['steps'] as String).split(','),
        imageUrl: maps[i]['imageUrl'],
        isAssetImage: maps[i]['isAssetImage'] == 1,
        prepTime: maps[i]['prepTime'],
        servings: maps[i]['servings'],
        isFavorite: maps[i]['isFavorite'] == 1,
        createdAt: DateTime.parse(maps[i]['createdAt']),
        category: maps[i]['category'] ?? 'Makanan',
      );
    });
  }

  // Get recipes by category
  Future<List<Recipe>> getRecipesByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    
    print('📂 Found ${maps.length} recipes in category: $category');
    
    return List.generate(maps.length, (i) {
      return Recipe(
        id: maps[i]['id'],
        title: maps[i]['title'],
        description: maps[i]['description'],
        ingredients: (maps[i]['ingredients'] as String).split(','),
        steps: (maps[i]['steps'] as String).split(','),
        imageUrl: maps[i]['imageUrl'],
        isAssetImage: maps[i]['isAssetImage'] == 1,
        prepTime: maps[i]['prepTime'],
        servings: maps[i]['servings'],
        isFavorite: maps[i]['isFavorite'] == 1,
        createdAt: DateTime.parse(maps[i]['createdAt']),
        category: maps[i]['category'] ?? 'Makanan',
      );
    });
  }

  // Get all unique categories
  Future<List<String>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT category FROM recipes ORDER BY category',
    );
    
    return maps.map((map) => map['category'] as String).toList();
  }

  // Get count of recipes by category
  Future<int> getRecipeCountByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT COUNT(*) as count FROM recipes WHERE category = ?',
      [category],
    );
    
    return maps.first['count'] as int;
  }

  // Update recipe
  Future<void> updateRecipe(Recipe recipe) async {
    final db = await database;
    await db.update(
      'recipes',
      {
        'title': recipe.title,
        'description': recipe.description,
        'ingredients': recipe.ingredients.join(','),
        'steps': recipe.steps.join(','),
        'imageUrl': recipe.imageUrl,
        'isAssetImage': recipe.isAssetImage ? 1 : 0,
        'prepTime': recipe.prepTime,
        'servings': recipe.servings,
        'isFavorite': recipe.isFavorite ? 1 : 0,
        'createdAt': recipe.createdAt.toIso8601String(),
        'category': recipe.category,
      },
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  // Delete recipe
  Future<void> deleteRecipe(String id) async {
    final db = await database;
    await db.delete(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Toggle favorite
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await database;
    await db.update(
      'recipes',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get favorite recipes
  Future<List<Recipe>> getFavoriteRecipes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Recipe(
        id: maps[i]['id'],
        title: maps[i]['title'],
        description: maps[i]['description'],
        ingredients: (maps[i]['ingredients'] as String).split(','),
        steps: (maps[i]['steps'] as String).split(','),
        imageUrl: maps[i]['imageUrl'],
        isAssetImage: maps[i]['isAssetImage'] == 1,
        prepTime: maps[i]['prepTime'],
        servings: maps[i]['servings'],
        isFavorite: maps[i]['isFavorite'] == 1,
        createdAt: DateTime.parse(maps[i]['createdAt']),
        category: maps[i]['category'] ?? 'Makanan',
      );
    });
  }

  // Clear all data (for testing)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('recipes');
    print('🗑️ All recipes deleted');
  }

  // Insert multiple recipes
  Future<void> insertMultipleRecipes(List<Recipe> recipes) async {
    for (var recipe in recipes) {
      await insertRecipe(recipe);
    }
  }

  Future getProfile() async {}

  Future<void> insertOrUpdateProfile({required String name, required String email, required String imagePath}) async {}
}