
import 'package:flutter/material.dart';
import 'package:myapp/providers/theme_provider.dart';
import 'package:provider/provider.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildSectionTitle(context, 'Görünüm Ayarları'),
          const SizedBox(height: 10),
          _buildThemeSwitch(context, themeProvider),
          const Divider(height: 40, thickness: 1),
          _buildSectionTitle(context, 'Uygulama Bilgileri'),
          const SizedBox(height: 10),
          _buildInfoTile(context, 'Versiyon', '1.1.0'),
          _buildInfoTile(context, 'Geliştirici', 'Gemini AI'),
          const Divider(height: 40, thickness: 1),
          _buildSectionTitle(context, 'Destek'),
          const SizedBox(height: 10),
          _buildActionTile(context, 'Geri Bildirim Gönder', Icons.feedback_outlined, () {
            // Geri bildirim gönderme fonksiyonu buraya eklenebilir
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bu özellik yakında eklenecektir.')),
            );
          }),
          _buildActionTile(context, 'Hata Raporla', Icons.bug_report_outlined, () {
            // Hata raporlama fonksiyonu buraya eklenebilir
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bu özellik yakında eklenecektir.')),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildThemeSwitch(BuildContext context, ThemeProvider themeProvider) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: Text('Koyu Mod', style: theme.textTheme.bodyLarge),
        subtitle: Text(
          themeProvider.isDarkMode ? 'Karanlığın gücü seninle olsun' : 'Aydınlık tarafa geç',
          style: theme.textTheme.bodyMedium,
        ),
        value: themeProvider.isDarkMode,
        onChanged: (value) {
          themeProvider.toggleTheme(value);
        },
        activeColor: theme.colorScheme.primary,
        secondary: Icon(
          themeProvider.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_rounded,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, String title, String subtitle) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(title, style: theme.textTheme.bodyLarge),
        trailing: Text(subtitle, style: theme.textTheme.bodyMedium),
      ),
    );
  }

  Widget _buildActionTile(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: theme.textTheme.bodyLarge),
        onTap: onTap,
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      ),
    );
  }
}
