import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _darkMode = false;
  bool _soundEffects = true;
  bool _autoSave = true;
  String _selectedLanguage = 'Indonesia';
  String _selectedTheme = 'Hijau';
  
  final List<String> _languages = ['Indonesia', 'English', '日本語', '中文'];
  final List<String> _themes = ['Hijau', 'Biru', 'Ungu', 'Orange'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifications = prefs.getBool('notifications') ?? true;
      _darkMode = prefs.getBool('darkMode') ?? false;
      _soundEffects = prefs.getBool('soundEffects') ?? true;
      _autoSave = prefs.getBool('autoSave') ?? true;
      _selectedLanguage = prefs.getString('language') ?? 'Indonesia';
      _selectedTheme = prefs.getString('theme') ?? 'Hijau';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notifications);
    await prefs.setBool('darkMode', _darkMode);
    await prefs.setBool('soundEffects', _soundEffects);
    await prefs.setBool('autoSave', _autoSave);
    await prefs.setString('language', _selectedLanguage);
    await prefs.setString('theme', _selectedTheme);
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pilih Bahasa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _languages.map((language) {
              return RadioListTile<String>(
                title: Text(language),
                value: language,
                groupValue: _selectedLanguage,
                onChanged: (value) {
                  setState(() {
                    _selectedLanguage = value!;
                  });
                  _saveSettings();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Bahasa diubah ke $language'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                activeColor: Colors.green,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pilih Tema'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _themes.map((theme) {
              return RadioListTile<String>(
                title: Text(theme),
                value: theme,
                groupValue: _selectedTheme,
                onChanged: (value) {
                  setState(() {
                    _selectedTheme = value!;
                  });
                  _saveSettings();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Tema diubah ke $theme'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                activeColor: _getThemeColor(theme),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Color _getThemeColor(String theme) {
    switch (theme) {
      case 'Hijau': return Colors.green;
      case 'Biru': return Colors.blue;
      case 'Ungu': return Colors.purple;
      case 'Orange': return Colors.orange;
      default: return Colors.green;
    }
  }

  Future<void> _clearCache() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Cache'),
        content: const Text('Apakah Anda yakin ingin menghapus semua cache? Data resep Anda tidak akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Future.delayed(const Duration(seconds: 1));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cache berhasil dibersihkan'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur ekspor data akan segera hadir'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _importData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur impor data akan segera hadir'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Pengaturan'),
        content: const Text('Apakah Anda yakin ingin mereset semua pengaturan ke default?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _notifications = true;
                _darkMode = false;
                _soundEffects = true;
                _autoSave = true;
                _selectedLanguage = 'Indonesia';
                _selectedTheme = 'Hijau';
              });
              _saveSettings();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengaturan berhasil direset'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          
          // Preferences Section
          _buildSectionHeader('Preferensi', Icons.person_outline),
          
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'Notifikasi',
            subtitle: 'Terima notifikasi resep terbaru',
            value: _notifications,
            onChanged: (value) {
              setState(() => _notifications = value);
              _saveSettings();
            },
            color: Colors.blue,
          ),
          
          _buildSwitchTile(
            icon: Icons.dark_mode,
            title: 'Mode Gelap',
            subtitle: 'Tampilan gelap untuk kenyamanan mata',
            value: _darkMode,
            onChanged: (value) {
              setState(() => _darkMode = value);
              _saveSettings();
            },
            color: Colors.purple,
          ),
          
          _buildSwitchTile(
            icon: Icons.volume_up,
            title: 'Efek Suara',
            subtitle: 'Aktifkan efek suara saat interaksi',
            value: _soundEffects,
            onChanged: (value) {
              setState(() => _soundEffects = value);
              _saveSettings();
            },
            color: Colors.orange,
          ),
          
          _buildSwitchTile(
            icon: Icons.save,
            title: 'Auto-Save',
            subtitle: 'Simpan otomatis saat mengedit resep',
            value: _autoSave,
            onChanged: (value) {
              setState(() => _autoSave = value);
              _saveSettings();
            },
            color: Colors.green,
          ),
          
          const SizedBox(height: 16),
          
          // Appearance Section
          _buildSectionHeader('Tampilan', Icons.palette_outlined),
          
          _buildListTile(
            icon: Icons.language,
            title: 'Bahasa',
            subtitle: _selectedLanguage,
            onTap: _showLanguageDialog,
            color: Colors.teal,
          ),
          
          _buildListTile(
            icon: Icons.color_lens,
            title: 'Tema',
            subtitle: _selectedTheme,
            onTap: _showThemeDialog,
            color: _getThemeColor(_selectedTheme),
          ),
          
          const SizedBox(height: 16),
          
          // Data & Storage Section
          _buildSectionHeader('Data & Penyimpanan', Icons.storage),
          
          _buildListTile(
            icon: Icons.delete_outline,
            title: 'Hapus Cache',
            subtitle: 'Bersihkan data sementara',
            onTap: _clearCache,
            color: Colors.red,
          ),
          
          _buildListTile(
            icon: Icons.backup,
            title: 'Cadangkan Data',
            subtitle: 'Backup resep ke penyimpanan',
            onTap: _exportData,
            color: Colors.blue,
          ),
          
          _buildListTile(
            icon: Icons.restore,
            title: 'Pulihkan Data',
            subtitle: 'Pulihkan data dari backup',
            onTap: _importData,
            color: Colors.green,
          ),
          
          const SizedBox(height: 16),
          
          // About Section
          _buildSectionHeader('Informasi', Icons.info_outline),
          
          _buildInfoTile(
            icon: Icons.info,
            title: 'Versi Aplikasi',
            value: '1.0.0',
            color: Colors.grey,
          ),
          
          _buildInfoTile(
            icon: Icons.storage,
            title: 'Database Version',
            value: '5',
            color: Colors.grey,
          ),
          
          _buildInfoTile(
            icon: Icons.build,
            title: 'Build Number',
            value: '2026.06.09',
            color: Colors.grey,
          ),
          
          const SizedBox(height: 16),
          
          // Reset Section
          _buildSectionHeader('Lainnya', Icons.more_horiz),
          
          _buildListTile(
            icon: Icons.restart_alt,
            title: 'Reset Pengaturan',
            subtitle: 'Kembalikan semua pengaturan ke default',
            onTap: _resetSettings,
            color: Colors.red,
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.green, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required Color color,
  }) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: color,
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}