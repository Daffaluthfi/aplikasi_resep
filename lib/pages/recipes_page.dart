import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../database/database_helper.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_page.dart';
import 'add_edit_recipe_page.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key, required String initialCategory});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  List<Recipe> recipes = [];
  List<Recipe> filteredRecipes = [];
  String _searchQuery = '';
  bool _isLoading = true;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final allRecipes = await _dbHelper.getAllRecipes();
      debugPrint('📱 Loaded ${allRecipes.length} recipes from database');
      
      // Debug: tampilkan informasi gambar setiap resep
      for (var recipe in allRecipes) {
        debugPrint('📷 Recipe: ${recipe.title}');
        debugPrint('   Image URL: ${recipe.imageUrl}');
        debugPrint('   Is Asset: ${recipe.isAssetImage}');
        if (!recipe.isAssetImage && !recipe.imageUrl.startsWith('http')) {
          final fileExists = File(recipe.imageUrl).existsSync();
          debugPrint('   File exists: $fileExists');
        }
      }
      
      if (mounted) {
        setState(() {
          recipes = allRecipes;
          filteredRecipes = allRecipes;
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading recipes: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _searchRecipes(String query) async {
    if (!mounted) return;
    
    setState(() {
      _searchQuery = query;
      _isLoading = true;
    });

    try {
      List<Recipe> results;
      if (query.isEmpty) {
        results = await _dbHelper.getAllRecipes();
      } else {
        results = await _dbHelper.searchRecipes(query);
      }
      
      debugPrint('🔍 Search results for "$query": ${results.length} recipes');
      
      if (mounted) {
        setState(() {
          filteredRecipes = results;
        });
      }
    } catch (e) {
      debugPrint('❌ Error searching recipes: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencari resep: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite(String recipeId, bool currentFavorite) async {
    try {
      await _dbHelper.toggleFavorite(recipeId, !currentFavorite);
      
      if (mounted) {
        // Update local lists
        setState(() {
          final index = recipes.indexWhere((r) => r.id == recipeId);
          if (index != -1) {
            recipes[index] = recipes[index].copyWith(isFavorite: !currentFavorite);
          }
          
          final filteredIndex = filteredRecipes.indexWhere((r) => r.id == recipeId);
          if (filteredIndex != -1) {
            filteredRecipes[filteredIndex] = filteredRecipes[filteredIndex].copyWith(isFavorite: !currentFavorite);
          }
        });
      }
    } catch (e) {
      debugPrint('❌ Error toggling favorite: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah favorit: $e')),
        );
      }
    }
  }

  Future<void> _addRecipe(Recipe newRecipe) async {
    try {
      debugPrint('📝 Adding new recipe: ${newRecipe.title}');
      debugPrint('📷 Image URL: ${newRecipe.imageUrl}');
      debugPrint('📷 Is Asset: ${newRecipe.isAssetImage}');
      
      // Validasi gambar
      String imageUrl = newRecipe.imageUrl;
      bool isAssetImage = newRecipe.isAssetImage;
      
      // Jika gambar dari galeri, pastikan file ada
      if (!isAssetImage && imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
        final imageFile = File(imageUrl);
        final bool fileExists = await imageFile.exists();
        if (fileExists) {
          debugPrint('✅ Gambar ditemukan di: $imageUrl');
          debugPrint('📏 File size: ${await imageFile.length()} bytes');
        } else {
          debugPrint('⚠️ Gambar tidak ditemukan: $imageUrl');
          // Gunakan gambar default
          imageUrl = 'https://placehold.co/600x400/4CAF50/FFFFFF?text=Resep+Baru';
          isAssetImage = false;
        }
      }
      
      final recipe = Recipe(
        id: newRecipe.id,
        title: newRecipe.title,
        description: newRecipe.description,
        ingredients: newRecipe.ingredients,
        steps: newRecipe.steps,
        imageUrl: imageUrl,
        isAssetImage: isAssetImage,
        prepTime: newRecipe.prepTime,
        servings: newRecipe.servings,
        isFavorite: newRecipe.isFavorite,
        createdAt: newRecipe.createdAt,
      );
      
      await _dbHelper.insertRecipe(recipe);
      debugPrint('✅ Recipe inserted to database');
      
      await _loadRecipes();
      
      if (_searchQuery.isNotEmpty && mounted) {
        await _searchRecipes(_searchQuery);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resep berhasil ditambahkan')),
        );
      }
    } catch (e) {
      debugPrint('❌ Error adding recipe: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan resep: $e')),
        );
      }
    }
  }

  Future<void> _updateRecipe(Recipe updatedRecipe) async {
    try {
      debugPrint('✏️ Updating recipe: ${updatedRecipe.title}');
      await _dbHelper.updateRecipe(updatedRecipe);
      await _loadRecipes();
      
      if (_searchQuery.isNotEmpty && mounted) {
        await _searchRecipes(_searchQuery);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resep berhasil diupdate')),
        );
      }
    } catch (e) {
      debugPrint('❌ Error updating recipe: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengupdate resep: $e')),
        );
      }
    }
  }

  Future<void> _deleteRecipe(String recipeId) async {
    try {
      debugPrint('🗑️ Deleting recipe: $recipeId');
      
      // Hapus gambar dari storage jika ada
      final recipe = recipes.firstWhere((r) => r.id == recipeId);
      if (!recipe.isAssetImage && !recipe.imageUrl.startsWith('http') && recipe.imageUrl.isNotEmpty) {
        final imageFile = File(recipe.imageUrl);
        final bool fileExists = await imageFile.exists();
        if (fileExists) {
          await imageFile.delete();
          debugPrint('🗑️ Deleted image: ${recipe.imageUrl}');
        } else {
          debugPrint('⚠️ Image file not found: ${recipe.imageUrl}');
        }
      }
      
      await _dbHelper.deleteRecipe(recipeId);
      await _loadRecipes();
      
      if (_searchQuery.isNotEmpty && mounted) {
        await _searchRecipes(_searchQuery);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resep berhasil dihapus')),
        );
      }
    } catch (e) {
      debugPrint('❌ Error deleting recipe: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus resep: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Resep'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 5,
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari resep...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.green[600]),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: Colors.grey[500]),
                        onPressed: () {
                          _searchRecipes('');
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              onChanged: (value) {
                _searchRecipes(value);
              },
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat data...'),
                ],
              ),
            )
          : filteredRecipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty
                            ? 'Belum ada resep'
                            : 'Tidak ada resep ditemukan',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_searchQuery.isNotEmpty)
                        Text(
                          'Coba dengan kata kunci lain',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (_searchQuery.isEmpty)
                        ElevatedButton.icon(
                          onPressed: () async {
                            final newRecipe = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddEditRecipePage(),
                              ),
                            );
                            if (newRecipe != null && newRecipe is Recipe && mounted) {
                              await _addRecipe(newRecipe);
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Resep Pertama'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRecipes,
                  child: ListView.builder(
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];
                      return RecipeCard(
                        key: ValueKey(recipe.id),
                        recipe: recipe,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecipeDetailPage(recipe: recipe),
                            ),
                          );
                          
                          if (result != null && mounted) {
                            if (result is Recipe) {
                              if (result.title == 'DELETE') {
                                await _deleteRecipe(recipe.id);
                              } else {
                                await _updateRecipe(result);
                              }
                            }
                          }
                        },
                        onFavoriteToggle: () => _toggleFavorite(recipe.id, recipe.isFavorite),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newRecipe = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditRecipePage(),
            ),
          );
          
          if (newRecipe != null && newRecipe is Recipe && mounted) {
            await _addRecipe(newRecipe);
          }
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}