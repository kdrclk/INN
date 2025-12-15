
import 'package:flutter/material.dart';
import 'package:myapp/providers/theme_provider.dart';
import 'package:myapp/screens/profile_screen.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/database_seeder.dart';
import 'package:provider/provider.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _notificationsEnabled = true;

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
          
          _buildSectionTitle(context, 'Bildirimler'),
          const SizedBox(height: 10),
          _buildNotificationSwitch(context),
          const Divider(height: 40, thickness: 1),

          _buildSectionTitle(context, 'Uygulama Bilgileri'),
          const SizedBox(height: 10),
          _buildInfoTile(context, 'Versiyon', '1.1.0'),
          _buildInfoTile(context, 'Geliştirici', 'Gemini AI'),
          const Divider(height: 40, thickness: 1),
          
          _buildSectionTitle(context, 'Hesap'),
          const SizedBox(height: 10),
          _buildActionTile(context, 'Profilim', Icons.person_outline_rounded, () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }),
          _buildActionTile(context, 'Çıkış Yap', Icons.logout_rounded, () async {
            await AuthService().signOut();
            // Main.dart stream'i sayesinde otomatik olarak Login ekranına dönecektir.
          }, color: Colors.red),
          
          const Divider(height: 40, thickness: 1),
          _buildSectionTitle(context, 'Geliştirici Araçları'),
          const SizedBox(height: 10),
          _buildActionTile(context, 'Veritabanını Onar/Sıfırla', Icons.build_circle_outlined, () async {
             showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Veritabanı Sıfırlama'),
                content: const Text('Tüm veritabanı silinecek ve varsayılan verilerle (blueprint\'e uygun) tekrar oluşturulacak. Emin misiniz?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veritabanı sıfırlanıyor...')));
                      try {
                        await DatabaseSeeder().seedDatabase();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veritabanı başarıyla güncellendi!'), backgroundColor: Colors.green));
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
                        }
                      }
                    },
                    child: const Text('Sıfırla', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          }, color: Colors.orange),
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
        activeThumbColor: theme.colorScheme.primary,
        secondary: Icon(
          themeProvider.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_rounded,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildNotificationSwitch(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: Text('Alarm Bildirimleri', style: theme.textTheme.bodyLarge),
        subtitle: Text(
          _notificationsEnabled ? 'Bildirimler açık' : 'Bildirimler kapalı',
          style: theme.textTheme.bodyMedium,
        ),
        value: _notificationsEnabled,
        onChanged: (value) {
          setState(() {
            _notificationsEnabled = value;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Bildirimler ${value ? "açıldı" : "kapatıldı"}.')),
          );
        },
        activeThumbColor: theme.colorScheme.primary,
        secondary: Icon(
          _notificationsEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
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

  Widget _buildActionTile(BuildContext context, String title, IconData icon, VoidCallback onTap, {Color? color}) {
    final theme = Theme.of(context);
    final iconColor = color ?? theme.colorScheme.primary;
    final textColor = color ?? theme.textTheme.bodyLarge?.color;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: theme.textTheme.bodyLarge?.copyWith(color: textColor)),
        onTap: onTap,
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      ),
    );
  }
}
