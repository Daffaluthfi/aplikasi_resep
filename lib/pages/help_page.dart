import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@resepku.com',
      query: 'subject=Bantuan Aplikasi ResepKu',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint('Could not launch $emailUri');
      ScaffoldMessenger.of(globalContext!).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka email client'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Global context untuk snackbar
  static BuildContext? globalContext;

  @override
  Widget build(BuildContext context) {
    globalContext = context;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Bantuan'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          
          // ==================== PANDUAN PENGGUNAAN ====================
          _buildCategoryHeader('Panduan Penggunaan', Icons.menu_book),
          
          // Cara Menambah Resep
          _buildHelpItem(
            title: '📝 Cara Menambah Resep',
            description: '1. Buka halaman "Resep" di bottom navigation\n'
                '2. Tekan tombol + (Floating Action Button) di pojok kanan bawah\n'
                '3. Isi formulir resep dengan lengkap:\n'
                '   • Judul resep\n'
                '   • Deskripsi resep\n'
                '   • Waktu masak\n'
                '   • Jumlah porsi\n'
                '   • Bahan-bahan\n'
                '   • Langkah-langkah memasak\n'
                '4. Tambahkan gambar (opsional) dari galeri/kamera\n'
                '5. Tekan tombol "Simpan" di pojok kanan atas',
            icon: Icons.add_circle_outline,
          ),
          
          // Cara Mengedit Resep
          _buildHelpItem(
            title: '✏️ Cara Mengedit Resep',
            description: '1. Buka halaman "Resep" dan pilih resep yang ingin diedit\n'
                '2. Tekan kartu resep untuk melihat detail\n'
                '3. Di halaman detail, tekan ikon pensil di pojok kanan atas\n'
                '4. Edit informasi yang diperlukan\n'
                '5. Tekan tombol "Simpan" untuk menyimpan perubahan',
            icon: Icons.edit,
          ),
          
          // Cara Menghapus Resep
          _buildHelpItem(
            title: '🗑️ Cara Menghapus Resep',
            description: '1. Buka halaman detail resep yang ingin dihapus\n'
                '2. Tekan ikon tempat sampah di pojok kanan atas\n'
                '3. Konfirmasi penghapusan dengan menekan "Hapus"\n'
                '4. Resep akan otomatis terhapus dari daftar',
            icon: Icons.delete_outline,
          ),
          
          // Cara Menambah ke Favorit
          _buildHelpItem(
            title: '❤️ Cara Menambah ke Favorit',
            description: '1. Buka halaman "Resep"\n'
                '2. Tekan ikon hati (♡) pada kartu resep\n'
                '3. Ikon akan berubah menjadi merah (❤️) dan resep tersimpan di favorit\n'
                '4. Untuk menghapus dari favorit, tekan ikon hati lagi',
            icon: Icons.favorite_border,
          ),
          
          // Cara Melihat Resep Favorit
          _buildHelpItem(
            title: '⭐ Cara Melihat Resep Favorit',
            description: '1. Buka tab "Favorit" di bottom navigation\n'
                '2. Semua resep favorit akan ditampilkan\n'
                '3. Tekan kartu resep untuk melihat detail\n'
                '4. Tekan ikon hati untuk menghapus dari favorit',
            icon: Icons.favorite,
          ),
          
          // Cara Mencari Resep
          _buildHelpItem(
            title: '🔍 Cara Mencari Resep',
            description: '1. Buka halaman "Resep"\n'
                '2. Gunakan kolom pencarian di bagian atas\n'
                '3. Ketik kata kunci (judul atau deskripsi resep)\n'
                '4. Hasil pencarian akan muncul otomatis\n'
                '5. Tekan ikon X untuk menghapus pencarian',
            icon: Icons.search,
          ),
          
          // Cara Mengganti Foto Profil
          _buildHelpItem(
            title: '📸 Cara Mengganti Foto Profil',
            description: '1. Buka tab "Profil" di bottom navigation\n'
                '2. Tekan ikon kamera pada avatar profil\n'
                '3. Pilih sumber gambar:\n'
                '   • Ambil Foto (menggunakan kamera)\n'
                '   • Pilih dari Galeri (dari penyimpanan)\n'
                '4. Gambar akan otomatis tersimpan',
            icon: Icons.camera_alt,
          ),
          
          // Cara Mengedit Profil
          _buildHelpItem(
            title: '👤 Cara Mengedit Profil',
            description: '1. Buka tab "Profil" di bottom navigation\n'
                '2. Tekan ikon pensil di samping nama atau email\n'
                '3. Masukkan nama/email baru\n'
                '4. Tekan tombol "Simpan"',
            icon: Icons.person,
          ),
          
          const Divider(height: 32),
          
          // ==================== PERTANYAAN UMUM (FAQ) ====================
          _buildCategoryHeader('Pertanyaan Umum (FAQ)', Icons.help_outline),
          
          _buildFaqItem(
            question: 'Apakah data resep aman?',
            answer: 'Ya, semua data resep disimpan secara lokal di database SQLite pada perangkat Anda. Data tidak dikirim ke server manapun.',
          ),
          _buildFaqItem(
            question: 'Berapa banyak resep yang bisa disimpan?',
            answer: 'Tidak ada batasan jumlah resep selama ruang penyimpanan perangkat mencukupi. Aplikasi ini dapat menyimpan ribuan resep.',
          ),
          _buildFaqItem(
            question: 'Apakah gambar yang diambil dari galeri akan hilang?',
            answer: 'Tidak, gambar akan disalin ke direktori aplikasi sehingga tetap aman meskipun gambar asli di galeri dihapus.',
          ),
          _buildFaqItem(
            question: 'Bagaimana cara menghapus cache?',
            answer: 'Buka tab "Profil" → "Pengaturan" → "Hapus Cache". Ini akan membersihkan data sementara tanpa menghapus resep.',
          ),
          _buildFaqItem(
            question: 'Apakah bisa mengimpor resep dari aplikasi lain?',
            answer: 'Fitur ini akan tersedia pada update selanjutnya. Pantau terus perkembangan aplikasi kami.',
          ),
          _buildFaqItem(
            question: 'Bagaimana cara mencadangkan data?',
            answer: 'Fitur cadangan data akan tersedia pada versi berikutnya. Saat ini data tersimpan aman di perangkat Anda.',
          ),
          
          const SizedBox(height: 24),
          
          // ==================== KONTAK SUPPORT ====================
          _buildCategoryHeader('Hubungi Kami', Icons.support_agent),
          
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[50]!, Colors.green[100]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.support_agent,
                    size: 48,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Butuh Bantuan Lain?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tim dukungan kami siap membantu Anda',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.email, color: Colors.green, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'support@resepku.com',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _launchEmail,
                  icon: const Icon(Icons.email),
                  label: const Text('Kirim Email'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Balasan akan dikirim dalam 1x24 jam',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.green, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.green, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        trailing: const Icon(Icons.keyboard_arrow_down, color: Colors.green),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              description,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem({
    required String question,
    required String answer,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.question_answer, color: Colors.green, size: 20),
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        trailing: const Icon(Icons.keyboard_arrow_down, color: Colors.green),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}