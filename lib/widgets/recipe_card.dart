import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recipe_model.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            SizedBox(
              width: 100,
              height: 100,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
                child: _buildImage(),
              ),
            ),
            // Content Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            recipe.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            recipe.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: recipe.isFavorite ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                          onPressed: onFavoriteToggle,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.prepTime} min',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.people, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.servings} porsi',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    const double imageSize = 100;
    
    debugPrint('========== BUILDING IMAGE FOR: ${recipe.title} ==========');
    debugPrint('Image URL: ${recipe.imageUrl}');
    debugPrint('Is Asset: ${recipe.isAssetImage}');
    
    // Placeholder widget
    Widget placeholder = Container(
      width: imageSize,
      height: imageSize,
      color: Colors.grey[200],
      child: const Icon(Icons.restaurant, size: 40, color: Colors.grey),
    );
    
    // CASE 1: Asset image
    if (recipe.isAssetImage) {
      debugPrint('🖼️ Attempting to load ASSET image: ${recipe.imageUrl}');
      return Image.asset(
        recipe.imageUrl,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ ERROR loading asset image: $error');
          debugPrint('   Path: ${recipe.imageUrl}');
          return placeholder;
        },
      );
    }
    
    // CASE 2: File image (from gallery/camera)
    if (recipe.imageUrl.isNotEmpty && 
        !recipe.imageUrl.startsWith('http') && 
        !recipe.imageUrl.startsWith('https')) {
      debugPrint('🖼️ Attempting to load FILE image: ${recipe.imageUrl}');
      
      final File imageFile = File(recipe.imageUrl);
      final bool fileExists = imageFile.existsSync();
      debugPrint('   File exists: $fileExists');
      
      if (fileExists) {
        try {
          return Image.file(
            imageFile,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('❌ ERROR loading file image: $error');
              return placeholder;
            },
          );
        } catch (e) {
          debugPrint('❌ Exception loading file: $e');
          return placeholder;
        }
      } else {
        debugPrint('⚠️ File does NOT exist at path: ${recipe.imageUrl}');
        return placeholder;
      }
    }
    
    // CASE 3: Network image
    if (recipe.imageUrl.isNotEmpty && 
        (recipe.imageUrl.startsWith('http') || recipe.imageUrl.startsWith('https'))) {
      debugPrint('🖼️ Attempting to load NETWORK image: ${recipe.imageUrl}');
      return Image.network(
        recipe.imageUrl,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            debugPrint('✅ Network image loaded successfully');
            return child;
          }
          return Center(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ ERROR loading network image: $error');
          return placeholder;
        },
      );
    }
    
    // CASE 4: No image
    debugPrint('⚠️ No valid image source found');
    return placeholder;
  }
}