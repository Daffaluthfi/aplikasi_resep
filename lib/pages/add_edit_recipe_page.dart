import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/recipe_model.dart';

class AddEditRecipePage extends StatefulWidget {
  final Recipe? recipe;
  
  const AddEditRecipePage({super.key, this.recipe});

  @override
  State<AddEditRecipePage> createState() => _AddEditRecipePageState();
}

class _AddEditRecipePageState extends State<AddEditRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _servingsController = TextEditingController();
  
  List<String> _ingredients = [];
  List<String> _steps = [];
  final _ingredientController = TextEditingController();
  final _stepController = TextEditingController();
  
  int _activeTab = 0;
  
  // Untuk gambar dari galeri/kamera
  File? _selectedImageFile;
  String? _savedImagePath;
  bool _isSavingImage = false;
  
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    debugPrint('================== INIT STATE ==================');
    debugPrint('Widget recipe: ${widget.recipe != null ? widget.recipe!.title : 'New Recipe'}');
    
    if (widget.recipe != null) {
      _titleController.text = widget.recipe!.title;
      _descriptionController.text = widget.recipe!.description;
      _prepTimeController.text = widget.recipe!.prepTime.toString();
      _servingsController.text = widget.recipe!.servings.toString();
      _ingredients = List.from(widget.recipe!.ingredients);
      _steps = List.from(widget.recipe!.steps);
      
      debugPrint('Existing recipe imageUrl: ${widget.recipe!.imageUrl}');
      debugPrint('Existing recipe isAssetImage: ${widget.recipe!.isAssetImage}');
      
      // Cek apakah gambar dari gallery
      if (widget.recipe!.imageUrl.contains('/recipe_images/') || 
          widget.recipe!.imageUrl.startsWith('/data') ||
          widget.recipe!.imageUrl.startsWith('/storage')) {
        _savedImagePath = widget.recipe!.imageUrl;
        _selectedImageFile = File(widget.recipe!.imageUrl);
        debugPrint('Image source: GALLERY - $_savedImagePath');
        debugPrint('File exists: ${_selectedImageFile?.existsSync()}');
      }
    } else {
      debugPrint('New recipe - no existing image');
    }
    debugPrint('=================================================');
  }

  @override
  void dispose() {
    debugPrint('Disposing AddEditRecipePage...');
    _titleController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _servingsController.dispose();
    _ingredientController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  // Fungsi untuk menyimpan gambar ke direktori lokal aplikasi (permanen)
  Future<String?> _saveImageToLocal(File imageFile) async {
    debugPrint('================== SAVE IMAGE TO LOCAL ==================');
    debugPrint('Original image path: ${imageFile.path}');
    debugPrint('Original file exists: ${await imageFile.exists()}');
    
    try {
      setState(() {
        _isSavingImage = true;
      });
      
      // Dapatkan direktori aplikasi
      final Directory directory = await getApplicationDocumentsDirectory();
      debugPrint('App documents directory: ${directory.path}');
      
      final Directory imagesDir = Directory('${directory.path}/recipe_images');
      debugPrint('Images directory path: ${imagesDir.path}');
      
      // Buat folder jika belum ada
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
        debugPrint('✅ Created recipe_images directory');
      } else {
        debugPrint('📁 recipe_images directory already exists');
      }
      
      // Generate nama file unik
      final String fileName = 'recipe_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final String savedPath = '${imagesDir.path}/$fileName';
      debugPrint('Generated filename: $fileName');
      debugPrint('Saved path: $savedPath');
      
      // Hapus gambar lama jika ada (untuk edit)
      if (_savedImagePath != null && _savedImagePath!.contains('/recipe_images/')) {
        debugPrint('Old image path exists: $_savedImagePath');
        final oldFile = File(_savedImagePath!);
        if (await oldFile.exists()) {
          await oldFile.delete();
          debugPrint('🗑️ Deleted old image: $_savedImagePath');
        } else {
          debugPrint('⚠️ Old image file not found');
        }
      }
      
      // Copy file ke direktori aplikasi
      final File savedImage = await imageFile.copy(savedPath);
      debugPrint('✅ Image saved to: $savedPath');
      debugPrint('Saved file exists: ${await savedImage.exists()}');
      debugPrint('Saved file size: ${await savedImage.length()} bytes');
      
      return savedImage.path;
    } catch (e) {
      debugPrint('❌ Error saving image: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isSavingImage = false;
        });
      }
      debugPrint('================== END SAVE IMAGE ==================');
    }
  }

  // Fungsi untuk mengambil gambar dari galeri
  Future<void> _pickImageFromGallery() async {
    debugPrint('================== PICK IMAGE FROM GALLERY ==================');
    if (_isSavingImage) {
      debugPrint('Currently saving image, skipping...');
      return;
    }
    
    try {
      debugPrint('Opening gallery...');
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        debugPrint('✅ Image picked from gallery: ${image.path}');
        debugPrint('Image name: ${path.basename(image.path)}');
        debugPrint('Image size: ${await File(image.path).length()} bytes');
        
        // Tampilkan loading
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Menyimpan gambar...'),
                ],
              ),
            ),
          );
        }
        
        final File imageFile = File(image.path);
        debugPrint('Image file exists: ${await imageFile.exists()}');
        
        // Simpan gambar ke direktori aplikasi
        final String? savedPath = await _saveImageToLocal(imageFile);
        
        if (mounted) {
          // Tutup loading dialog
          Navigator.pop(context);
          
          if (savedPath != null) {
            debugPrint('✅ Gallery image saved successfully to: $savedPath');
            setState(() {
              _selectedImageFile = File(savedPath);
              _savedImagePath = savedPath;
            });
            debugPrint('Saved image path in state: $_savedImagePath');
            _showSnackBar('Gambar berhasil disimpan', Colors.green);
          } else {
            debugPrint('❌ Failed to save gallery image');
            _showSnackBar('Gagal menyimpan gambar', Colors.red);
          }
        }
      } else {
        debugPrint('No image selected from gallery');
      }
    } catch (e) {
      debugPrint('❌ Error picking image from gallery: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      if (mounted) {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        _showSnackBar('Gagal memilih gambar: $e', Colors.red);
      }
    }
    debugPrint('================== END PICK GALLERY ==================');
  }

  // Fungsi untuk mengambil gambar dari kamera
  Future<void> _takePhotoFromCamera() async {
    debugPrint('================== TAKE PHOTO FROM CAMERA ==================');
    if (_isSavingImage) {
      debugPrint('Currently saving image, skipping...');
      return;
    }
    
    try {
      debugPrint('Opening camera...');
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (photo != null) {
        debugPrint('✅ Photo taken: ${photo.path}');
        debugPrint('Photo name: ${path.basename(photo.path)}');
        debugPrint('Photo size: ${await File(photo.path).length()} bytes');
        
        // Tampilkan loading
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Menyimpan foto...'),
                ],
              ),
            ),
          );
        }
        
        final File imageFile = File(photo.path);
        debugPrint('Photo file exists: ${await imageFile.exists()}');
        
        // Simpan gambar ke direktori aplikasi
        final String? savedPath = await _saveImageToLocal(imageFile);
        
        if (mounted) {
          // Tutup loading dialog
          Navigator.pop(context);
          
          if (savedPath != null) {
            debugPrint('✅ Photo saved successfully to: $savedPath');
            setState(() {
              _selectedImageFile = File(savedPath);
              _savedImagePath = savedPath;
            });
            debugPrint('Saved image path in state: $_savedImagePath');
            _showSnackBar('Foto berhasil disimpan', Colors.green);
          } else {
            debugPrint('❌ Failed to save photo');
            _showSnackBar('Gagal menyimpan foto', Colors.red);
          }
        }
      } else {
        debugPrint('No photo taken');
      }
    } catch (e) {
      debugPrint('❌ Error taking photo: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      if (mounted) {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        _showSnackBar('Gagal mengambil foto: $e', Colors.red);
      }
    }
    debugPrint('================== END TAKE PHOTO ==================');
  }

  // Fungsi untuk menghapus gambar yang tersimpan
  Future<void> _deleteSavedImage() async {
    debugPrint('================== DELETE SAVED IMAGE ==================');
    debugPrint('Image path to delete: $_savedImagePath');
    
    if (_savedImagePath != null && _savedImagePath!.isNotEmpty) {
      try {
        // Tampilkan dialog konfirmasi
        final bool? confirm = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus Gambar'),
            content: const Text('Apakah Anda yakin ingin menghapus gambar ini?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Hapus'),
              ),
            ],
          ),
        );
        
        if (confirm != true) {
          debugPrint('Image deletion cancelled');
          return;
        }
        
        final File file = File(_savedImagePath!);
        if (await file.exists()) {
          await file.delete();
          debugPrint('🗑️ Deleted image file: $_savedImagePath');
        } else {
          debugPrint('⚠️ Image file not found: $_savedImagePath');
        }
        
        setState(() {
          _selectedImageFile = null;
          _savedImagePath = null;
        });
        
        debugPrint('Image deleted from state');
        _showSnackBar('Gambar berhasil dihapus', Colors.orange);
      } catch (e) {
        debugPrint('❌ Error deleting image: $e');
        _showSnackBar('Gagal menghapus gambar', Colors.red);
      }
    } else {
      debugPrint('No image to delete');
    }
    debugPrint('================== END DELETE IMAGE ==================');
  }

  void _addIngredient() {
    if (_ingredientController.text.isNotEmpty) {
      debugPrint('Adding ingredient: ${_ingredientController.text}');
      setState(() {
        _ingredients.add(_ingredientController.text);
        _ingredientController.clear();
      });
      debugPrint('Total ingredients: ${_ingredients.length}');
    }
  }

  void _removeIngredient(int index) {
    debugPrint('Removing ingredient at index $index: ${_ingredients[index]}');
    setState(() {
      _ingredients.removeAt(index);
    });
    debugPrint('Remaining ingredients: ${_ingredients.length}');
  }

  void _addStep() {
    if (_stepController.text.isNotEmpty) {
      debugPrint('Adding step: ${_stepController.text}');
      setState(() {
        _steps.add(_stepController.text);
        _stepController.clear();
      });
      debugPrint('Total steps: ${_steps.length}');
    }
  }

  void _removeStep(int index) {
    debugPrint('Removing step at index $index: ${_steps[index]}');
    setState(() {
      _steps.removeAt(index);
    });
    debugPrint('Remaining steps: ${_steps.length}');
  }

  Future<void> _saveRecipe() async {
    debugPrint('================== SAVE RECIPE ==================');
    debugPrint('Form validation: ${_formKey.currentState!.validate()}');
    
    if (_formKey.currentState!.validate()) {
      debugPrint('Form is valid');
      
      if (_ingredients.isEmpty) {
        debugPrint('No ingredients added');
        _showSnackBar('Tambahkan minimal 1 bahan', Colors.orange);
        return;
      }
      
      if (_steps.isEmpty) {
        debugPrint('No steps added');
        _showSnackBar('Tambahkan minimal 1 langkah', Colors.orange);
        return;
      }

      String imageUrl;
      bool isAssetImage = false;
      
      // Hanya menggunakan gambar dari gallery/kamera
      if (_savedImagePath != null && _savedImagePath!.isNotEmpty) {
        imageUrl = _savedImagePath!;
        debugPrint('Gallery image URL: $imageUrl');
        
        // Verifikasi file gambar benar-benar ada
        final imageFile = File(imageUrl);
        final bool fileExists = await imageFile.exists();
        debugPrint('Image file exists: $fileExists');
        
        if (!fileExists) {
          debugPrint('Image file not found!');
          _showSnackBar('File gambar tidak ditemukan', Colors.red);
          return;
        }
        
        debugPrint('✅ Gallery image verified');
      } else {
        // Gunakan gambar default jika tidak ada gambar
        imageUrl = 'https://placehold.co/600x400/4CAF50/FFFFFF?text=Resep+Baru';
        debugPrint('No image selected, using default: $imageUrl');
      }

      final recipe = Recipe(
        id: widget.recipe?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        ingredients: _ingredients,
        steps: _steps,
        imageUrl: imageUrl,
        isAssetImage: isAssetImage,
        prepTime: int.parse(_prepTimeController.text),
        servings: int.parse(_servingsController.text),
        isFavorite: widget.recipe?.isFavorite ?? false,
        createdAt: widget.recipe?.createdAt ?? DateTime.now(),
      );
      
      debugPrint('✅ Recipe created successfully!');
      debugPrint('Recipe ID: ${recipe.id}');
      debugPrint('Recipe title: ${recipe.title}');
      debugPrint('Recipe imageUrl: ${recipe.imageUrl}');
      debugPrint('Recipe isAssetImage: ${recipe.isAssetImage}');
      debugPrint('================== END SAVE RECIPE ==================');
      
      Navigator.pop(context, recipe);
    } else {
      debugPrint('❌ Form validation failed');
      debugPrint('================== END SAVE RECIPE ==================');
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    debugPrint('SnackBar: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Widget preview gambar
  Widget _buildImagePreview() {
    if (_isSavingImage) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text('Menyimpan gambar...'),
            ],
          ),
        ),
      );
    }
    
    if (_selectedImageFile != null && _selectedImageFile!.existsSync()) {
      debugPrint('Displaying gallery image: ${_selectedImageFile!.path}');
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.file(
                _selectedImageFile!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                    onPressed: _deleteSavedImage,
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Gambar Tersimpan',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Belum ada gambar',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih gambar dari galeri atau kamera',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building AddEditRecipePage...');
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.recipe == null ? 'Tambah Resep Baru' : 'Edit Resep',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green[700],
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            debugPrint('Back button pressed');
            Navigator.pop(context);
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _saveRecipe,
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Simpan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Tab Bar
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _buildTabButton('Detail', 0, Icons.info_outline),
                  _buildTabButton('Bahan', 1, Icons.kitchen),
                  _buildTabButton('Langkah', 2, Icons.format_list_numbered),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _activeTab == 0 ? _buildDetailsTab() : 
                       _activeTab == 1 ? _buildIngredientsTab() : 
                       _buildStepsTab(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index, IconData icon) {
    final isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          debugPrint('Tab pressed: $title');
          setState(() {
            _activeTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.green[600] : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isActive ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview Gambar
        _buildImagePreview(),
        
        // Header dengan icon
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green[50]!, Colors.green[100]!],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[600],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.restaurant, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Resep',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Isi detail lengkap resep Anda',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Form fields
        _buildFormField(
          label: 'Judul Resep',
          hint: 'Masukkan judul resep',
          controller: _titleController,
          icon: Icons.title,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Judul resep tidak boleh kosong';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        
        _buildFormField(
          label: 'Deskripsi',
          hint: 'Tuliskan deskripsi singkat tentang resep',
          controller: _descriptionController,
          icon: Icons.description,
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Deskripsi tidak boleh kosong';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                label: 'Waktu Masak',
                hint: 'Menit',
                controller: _prepTimeController,
                icon: Icons.access_time,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Waktu tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildFormField(
                label: 'Jumlah Porsi',
                hint: 'Porsi',
                controller: _servingsController,
                icon: Icons.people,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Porsi tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Image Source Selection - Hanya Galeri dan Kamera
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.image, color: Colors.green[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Sumber Gambar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Tombol Pilih dari Galeri
              ElevatedButton.icon(
                onPressed: _pickImageFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Pilih dari Galeri'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[50],
                  foregroundColor: Colors.green[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 45),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Tombol Ambil Foto
              ElevatedButton.icon(
                onPressed: _takePhotoFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Ambil Foto'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[50],
                  foregroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange[50]!, Colors.orange[100]!],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[600],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.kitchen, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bahan-bahan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tambahkan semua bahan yang diperlukan',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_ingredients.length} bahan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[600],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // Input form untuk menambah bahan
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ingredientController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: 2 siung bawang putih',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.add_circle_outline, color: Colors.green[600]),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _addIngredient(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addIngredient,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text('Tambah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Daftar bahan
        _ingredients.isEmpty
            ? Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.kitchen, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada bahan',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tambahkan bahan di atas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _ingredients.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green[100],
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.green[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        _ingredients[index],
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeIngredient(index),
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildStepsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[50]!, Colors.blue[100]!],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[600],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.format_list_numbered, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Langkah Memasak',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Urutkan langkah memasak dengan benar',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_steps.length} langkah',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // Input form untuk menambah langkah
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _stepController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Panaskan minyak, tumis bawang hingga harum',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.add_circle_outline, color: Colors.blue[600]),
                  border: InputBorder.none,
                ),
                maxLines: 3,
                onSubmitted: (_) => _addStep(),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _addStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: const Text('Tambah Langkah'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Daftar langkah
        _steps.isEmpty
            ? Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.format_list_numbered, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada langkah',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tambahkan langkah memasak di atas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.blue[400]!, Colors.blue[600]!],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            _steps[index],
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _removeStep(index),
                          ),
                        ),
                        if (index < _steps.length - 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(color: Colors.grey[200], height: 1),
                          ),
                      ],
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildFormField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.green[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: validator,
      ),
    );
  }
}