import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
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
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('========== CREATING DATABASE VERSION $version ==========');
    
    // 1. Tabel recipes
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
        category TEXT DEFAULT 'Makanan'
      )
    ''');
    print('✅ Table "recipes" created');

    // 2. Tabel profile (untuk menyimpan data profil pengguna)
    await db.execute('''
      CREATE TABLE profile(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        imagePath TEXT,
        phone TEXT,
        address TEXT,
        bio TEXT,
        updatedAt TEXT NOT NULL
      )
    ''');
    print('✅ Table "profile" created');
    
    // 3. Insert default profile
    final now = DateTime.now().toIso8601String();
    await db.insert('profile', {
      'name': 'Chef Budiman',
      'email': 'chef.budiman@example.com',
      'imagePath': null,
      'phone': null,
      'address': null,
      'bio': 'Pencinta masakan Indonesia',
      'updatedAt': now,
    });
    print('✅ Default profile inserted');
    
    print('========== DATABASE CREATED SUCCESSFULLY ==========');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('========== UPGRADING DATABASE ==========');
    print('Old version: $oldVersion -> New version: $newVersion');
    
    if (oldVersion < 2) {
      // Tambah kolom category ke tabel recipes
      await db.execute('ALTER TABLE recipes ADD COLUMN category TEXT DEFAULT "Makanan"');
      print('✅ Added column category to recipes');
    }
    
    if (oldVersion < 3) {
      // Buat tabel profile
      await db.execute('''
        CREATE TABLE IF NOT EXISTS profile(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          imagePath TEXT,
          phone TEXT,
          address TEXT,
          bio TEXT,
          updatedAt TEXT NOT NULL
        )
      ''');
      print('✅ Table profile created');
      
      // Insert default profile
      final now = DateTime.now().toIso8601String();
      await db.insert('profile', {
        'name': 'Chef Budiman',
        'email': 'chef.budiman@example.com',
        'imagePath': null,
        'phone': null,
        'address': null,
        'bio': 'Pencinta masakan Indonesia',
        'updatedAt': now,
      });
      print('✅ Default profile inserted');
    }
    
    if (oldVersion < 4) {
      // Tambah kolom ke tabel profile
      try {
        await db.execute('ALTER TABLE profile ADD COLUMN phone TEXT');
        await db.execute('ALTER TABLE profile ADD COLUMN address TEXT');
        await db.execute('ALTER TABLE profile ADD COLUMN bio TEXT');
        print('✅ Added columns to profile');
      } catch (e) {
        print('Columns might already exist: $e');
      }
    }
    
    print('========== DATABASE UPGRADED ==========');
  }

  // ==================== RECIPE METHODS ====================
  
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

  Future<List<Recipe>> getRecipesByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'category = ?',
      whereArgs: [category],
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

  Future<void> deleteRecipe(String id) async {
    final db = await database;
    await db.delete(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await database;
    await db.update(
      'recipes',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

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

  // ==================== PROFILE METHODS ====================
  
  // Get profile (seharusnya hanya 1 row)
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('profile');
      
      if (maps.isNotEmpty) {
        print('✅ Profile found: ${maps.first['name']}');
        return maps.first;
      }
      print('⚠️ No profile found');
      return null;
    } catch (e) {
      print('❌ Error getting profile: $e');
      return null;
    }
  }

  // Insert or update profile
  Future<bool> insertOrUpdateProfile({
    required String name,
    required String email,
    String? imagePath,
    String? phone,
    String? address,
    String? bio,
  }) async {
    try {
      final db = await database;
      final existing = await getProfile();
      
      print('📝 Saving profile: name=$name, email=$email');
      print('📁 Image path: $imagePath');
      
      final now = DateTime.now().toIso8601String();
      
      if (existing != null) {
        // Update existing profile
        final result = await db.update(
          'profile',
          {
            'name': name,
            'email': email,
            'imagePath': imagePath,
            'phone': phone,
            'address': address,
            'bio': bio,
            'updatedAt': now,
          },
          where: 'id = ?',
          whereArgs: [existing['id']],
        );
        print('✅ Profile updated, rows affected: $result');
        return result > 0;
      } else {
        // Insert new profile
        final result = await db.insert('profile', {
          'name': name,
          'email': email,
          'imagePath': imagePath,
          'phone': phone,
          'address': address,
          'bio': bio,
          'updatedAt': now,
        });
        print('✅ Profile inserted, id: $result');
        return result > 0;
      }
    } catch (e) {
      print('❌ Error saving profile: $e');
      return false;
    }
  }

  // Update profile image only
  Future<bool> updateProfileImage(String imagePath) async {
    try {
      final db = await database;
      final existing = await getProfile();
      
      if (existing != null) {
        final result = await db.update(
          'profile',
          {
            'imagePath': imagePath,
            'updatedAt': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [existing['id']],
        );
        print('✅ Profile image updated');
        return result > 0;
      }
      return false;
    } catch (e) {
      print('❌ Error updating profile image: $e');
      return false;
    }
  }

  // Delete profile
  Future<void> deleteProfile() async {
    final db = await database;
    await db.delete('profile');
    print('🗑️ Profile deleted');
  }
  
  // Verify image exists
  Future<bool> verifyImageExists(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;
    try {
      final file = File(imagePath);
      final exists = await file.exists();
      print('🔍 Image exists at $imagePath: $exists');
      return exists;
    } catch (e) {
      print('❌ Error checking image: $e');
      return false;
    }
  }

  // Clear all data (for testing)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('recipes');
    await db.delete('profile');
    print('🗑️ All data cleared');
  }

  // Insert multiple recipes
  Future<void> insertMultipleRecipes(List<Recipe> recipes) async {
    for (var recipe in recipes) {
      await insertRecipe(recipe);
    }
  }
}