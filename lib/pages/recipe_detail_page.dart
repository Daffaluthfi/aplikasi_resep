import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import 'add_edit_recipe_page.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updatedRecipe = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditRecipePage(recipe: recipe),
                ),
              );
              if (updatedRecipe != null) {
                Navigator.pop(context, updatedRecipe);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hapus Resep'),
                  content: const Text('Apakah Anda yakin ingin menghapus resep ini?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context, Recipe(
                          id: recipe.id,
                          title: 'DELETE',
                          description: '',
                          ingredients: [],
                          steps: [],
                          imageUrl: '',
                          isAssetImage: false,
                          prepTime: 0,
                          servings: 0,
                          createdAt: DateTime.now(),
                        ));
                      },
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Widget gambar yang mendukung asset, file, dan network
            _buildRecipeImage(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInfoChip(
                        icon: Icons.access_time,
                        label: '${recipe.prepTime} menit',
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        icon: Icons.people,
                        label: '${recipe.servings} porsi',
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        icon: Icons.calendar_today,
                        label: _formatDate(recipe.createdAt),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Bahan-bahan:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...recipe.ingredients.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.key + 1}.',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(entry.value),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  const Text(
                    'Langkah-langkah:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...recipe.steps.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${entry.key + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(entry.value),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Method untuk menampilkan gambar (support asset, file lokal, dan network)
  Widget _buildRecipeImage() {
    const double imageHeight = 250;
    debugPrint('========== BUILDING DETAIL IMAGE ==========');
    debugPrint('Recipe: ${recipe.title}');
    debugPrint('Image URL: ${recipe.imageUrl}');
    debugPrint('Is Asset: ${recipe.isAssetImage}');
    
    // Placeholder widget untuk error
    Widget placeholder = Container(
      width: double.infinity,
      height: imageHeight,
      color: Colors.grey[300],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('Gambar tidak dapat dimuat'),
          ],
        ),
      ),
    );
    
    // Loading widget
    Widget loadingWidget = Container(
      width: double.infinity,
      height: imageHeight,
      color: Colors.grey[200],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 8),
            Text('Memuat gambar...'),
          ],
        ),
      ),
    );
    
    // CASE 1: Asset image
    if (recipe.isAssetImage) {
      debugPrint('🖼️ Loading ASSET image: ${recipe.imageUrl}');
      return Image.asset(
        recipe.imageUrl,
        width: double.infinity,
        height: imageHeight,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ Error loading asset image: $error');
          debugPrint('   Path: ${recipe.imageUrl}');
          return placeholder;
        },
      );
    }
    
    // CASE 2: File image (dari galeri/kamera)
    if (recipe.imageUrl.isNotEmpty && 
        !recipe.imageUrl.startsWith('http') && 
        !recipe.imageUrl.startsWith('https')) {
      debugPrint('🖼️ Loading FILE image: ${recipe.imageUrl}');
      
      final File imageFile = File(recipe.imageUrl);
      final bool fileExists = imageFile.existsSync();
      debugPrint('   File exists: $fileExists');
      
      if (fileExists) {
        try {
          return Image.file(
            imageFile,
            width: double.infinity,
            height: imageHeight,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('❌ Error loading file image: $error');
              return placeholder;
            },
          );
        } catch (e) {
          debugPrint('❌ Exception loading file: $e');
          return placeholder;
        }
      } else {
        debugPrint('⚠️ File does NOT exist: ${recipe.imageUrl}');
        return placeholder;
      }
    }
    
    // CASE 3: Network image
    if (recipe.imageUrl.isNotEmpty && 
        (recipe.imageUrl.startsWith('http') || recipe.imageUrl.startsWith('https'))) {
      debugPrint('🖼️ Loading NETWORK image: ${recipe.imageUrl}');
      return Image.network(
        recipe.imageUrl,
        width: double.infinity,
        height: imageHeight,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            debugPrint('✅ Network image loaded successfully');
            return child;
          }
          return loadingWidget;
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ Error loading network image: $error');
          return placeholder;
        },
      );
    }
    
    // CASE 4: No image
    debugPrint('⚠️ No valid image source found');
    return placeholder;
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      backgroundColor: Colors.grey[200],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}