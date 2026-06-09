import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/recipe_model.dart';
import 'recipe_detail_page.dart';
import 'recipes_page.dart';
import 'favorite_page.dart';
import 'profile_page.dart';
import 'main_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Recipe> recentRecipes = [];
  List<Recipe> favoriteRecipes = [];
  bool _isLoading = true;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Ambil semua resep dari database
      final allRecipes = await _dbHelper.getAllRecipes();
      
      // Ambil resep favorit dari database
      final favoriteRecipesFromDb = await _dbHelper.getFavoriteRecipes();
      
      setState(() {
        // Resep terbaru: 3 resep terakhir dari database
        recentRecipes = List.from(allRecipes.take(3));
        
        // Resep favorit: hanya yang isFavorite = true
        favoriteRecipes = List.from(favoriteRecipesFromDb.take(3));
        
        _isLoading = false;
      });
      
      debugPrint('========== HOME PAGE DATA ==========');
      debugPrint('Recent Recipes: ${recentRecipes.length}');
      debugPrint('Favorite Recipes: ${favoriteRecipes.length}');
      debugPrint('=====================================');
    } catch (e) {
      debugPrint('❌ Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk toggle favorite (update ke database)
  Future<void> _toggleFavorite(Recipe recipe) async {
    try {
      await _dbHelper.toggleFavorite(recipe.id, !recipe.isFavorite);
      await _loadData(); // Refresh data setelah toggle
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              recipe.isFavorite ? 'Dihapus dari favorit' : 'Ditambahkan ke favorit',
            ),
            backgroundColor: recipe.isFavorite ? Colors.orange : Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Error toggling favorite: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengubah favorit'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 250, 250, 250),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: Colors.green,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
           // Custom App Bar (tanpa tombol notifikasi)
SliverAppBar(
  expandedHeight: 100,
  floating: true,
  pinned: true,
  backgroundColor: Colors.green, // Ubah menjadi hijau
  elevation: 0,
  flexibleSpace: FlexibleSpaceBar(
    title: const Text(
      'Selamat Datang',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.white, // Ubah menjadi putih
      ),
    ),
    centerTitle: false,
    titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
    background: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.shade400, // Hijau lebih terang
            Colors.green.shade700, // Hijau lebih gelap
          ],
        ),
      ),
    ),
  ),
  // Hapus actions (tombol notifikasi)
),
            // Content
            SliverToBoxAdapter(
              child: _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 50),
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Memuat rekomendasi untuk Anda...'),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        
                        // Search Bar
                        _buildSearchBar(),
                        const SizedBox(height: 16),
                        
                        // Hero Banner
                        _buildHeroBanner(),
                        const SizedBox(height: 24),
                        
                        // Recent Recipes Section
                        _buildSectionHeader(
                          title: 'Resep Terbaru',
                          subtitle: 'Kreasi terbaru untuk Anda',
                          icon: Icons.fiber_new,
                          iconColor: Colors.green,
                          onSeeAll: () => _navigateToRecipes(),
                        ),
                        const SizedBox(height: 12),
                        _buildRecipeHorizontalList(recentRecipes),
                        const SizedBox(height: 24),
                        
                        // Favorite Recipes Section
                        _buildSectionHeader(
                          title: 'Resep Favorit',
                          subtitle: favoriteRecipes.isEmpty 
                              ? 'Belum ada resep favorit' 
                              : 'Koleksi favorit Anda',
                          icon: Icons.favorite,
                          iconColor: Colors.green,
                          onSeeAll: () => _navigateToFavorites(),
                        ),
                        const SizedBox(height: 12),
                        _buildFavoriteRecipeList(favoriteRecipes),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Cari resep favoritmu...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(Icons.search, color: Colors.green[600]),
          suffixIcon: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[500]!, Colors.green[700]!],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.tune,
              color: Colors.white,
              size: 18,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
        ),
        onTap: () => _navigateToRecipes(),
        readOnly: true,
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.shade400,
            Colors.green.shade700,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '🍳 Mulai Memasak',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Temukan resep lezat',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                  ),
                ),
                Text(
                  'untuk keluarga Anda',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _navigateToRecipes(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.kitchen,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: iconColor,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              minimumSize: Size.zero,
            ),
            child: const Text('Lihat Semua', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeHorizontalList(List<Recipe> recipes) {
    if (recipes.isEmpty) {
      return _buildEmptyState('Belum ada resep');
    }
    
    return SizedBox(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          return Container(
            width: 170,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildModernRecipeCard(recipes[index]),
          );
        },
      ),
    );
  }

  Widget _buildFavoriteRecipeList(List<Recipe> recipes) {
    if (recipes.isEmpty) {
      return _buildEmptyState('Belum ada resep favorit');
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildModernFavoriteCard(recipes[index]),
        );
      },
    );
  }

  Widget _buildModernRecipeCard(Recipe recipe) {
    return GestureDetector(
      onTap: () => _navigateToDetail(recipe),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: _buildRecipeImage(recipe),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 11, color: Colors.grey[500]),
                      const SizedBox(width: 2),
                      Text(
                        '${recipe.prepTime} min',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.star, size: 11, color: Colors.amber[600]),
                      const SizedBox(width: 2),
                      Text(
                        '4.5',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernFavoriteCard(Recipe recipe) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _navigateToDetail(recipe),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: _buildRecipeImage(recipe),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recipe.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.access_time, size: 10, color: Colors.green[600]),
                                const SizedBox(width: 3),
                                Text(
                                  '${recipe.prepTime} min',
                                  style: TextStyle(fontSize: 10, color: Colors.green[600]),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.people, size: 10, color: Colors.orange[600]),
                                const SizedBox(width: 3),
                                Text(
                                  '${recipe.servings} porsi',
                                  style: TextStyle(fontSize: 10, color: Colors.orange[600]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Favorite Icon Button
              IconButton(
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.isFavorite ? Colors.red : Colors.grey,
                  size: 22,
                ),
                onPressed: () => _toggleFavorite(recipe),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method untuk menampilkan gambar
  Widget _buildRecipeImage(Recipe recipe) {
    // Placeholder widget
    Widget placeholder = Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant, size: 30, color: Colors.grey[400]),
            const SizedBox(height: 4),
            Text(
              'No Image',
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
    
    // CASE 1: Asset image
    if (recipe.isAssetImage && recipe.imageUrl.isNotEmpty) {
      return Image.asset(
        recipe.imageUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }
    
    // CASE 2: File image (dari galeri/kamera)
    if (recipe.imageUrl.isNotEmpty && 
        !recipe.imageUrl.startsWith('http') && 
        !recipe.imageUrl.startsWith('https')) {
      final File imageFile = File(recipe.imageUrl);
      if (imageFile.existsSync()) {
        return Image.file(
          imageFile,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => placeholder,
        );
      }
      return placeholder;
    }
    
    // CASE 3: Network image
    if (recipe.imageUrl.isNotEmpty && 
        (recipe.imageUrl.startsWith('http') || recipe.imageUrl.startsWith('https'))) {
      return Image.network(
        recipe.imageUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }
    
    return placeholder;
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(Icons.restaurant_menu, size: 40, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailPage(recipe: recipe),
      ),
    );
  }

  void _navigateToRecipes() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RecipesPage(initialCategory: '',)),
    );
  }

  void _navigateToFavorites() {
    final mainPageState = context.findAncestorStateOfType<MainPageState>();
    if (mainPageState != null) {
      mainPageState.changeTab(2);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FavoritePage()),
      );
    }
  }
}