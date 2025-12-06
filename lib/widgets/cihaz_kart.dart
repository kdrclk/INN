
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:myapp/models/cihaz_model.dart';
import 'package:myapp/screens/cihaz_detay_screen.dart';

class CihazKart extends StatelessWidget {
  final String cihazId;

  const CihazKart({super.key, required this.cihazId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Canlı veritabanı yolunu dinle
    final DatabaseReference cihazRef = FirebaseDatabase.instance.ref('cihazlar_anlik/$cihazId');

    return StreamBuilder<DatabaseEvent>(
      stream: cihazRef.onValue,
      builder: (context, snapshot) {
        // Veri beklenirken veya ilk veri gelene kadar bir yükleme göstergesi göster
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const SizedBox(
              height: 150,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        // Hata varsa veya veritabanında bu cihaza ait veri yoksa bir mesaj göster
        if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.errorContainer,
            child: SizedBox(
              height: 150,
              child: Center(child: Text('Veri okunamadı: $cihazId')),
            ),
          );
        }

        // Veri geldi, Cihaz modeline dönüştür
        final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
        final Cihaz cihaz = Cihaz.fromMap(cihazId, data);
        final bool isOnline = cihaz.isOnline;

        // Ana Kart UI'ı
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CihazDetayScreen(cihazId: cihaz.id),
              ),
            );
          },
          child: Card(
            shadowColor: (isOnline ? theme.colorScheme.tertiary : theme.colorScheme.error).withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
              side: BorderSide(
                color: isOnline ? theme.colorScheme.tertiary.withOpacity(0.7) : theme.colorScheme.error.withOpacity(0.7),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKartBaslik(theme, cihaz.ad, isOnline),
                  const SizedBox(height: 16),
                  Divider(color: theme.dividerColor, thickness: 0.8),
                  const SizedBox(height: 12),
                  _buildSensorGostergeleri(theme, cihaz),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Kart başlığını oluşturan yardımcı metot
  Widget _buildKartBaslik(ThemeData theme, String cihazAd, bool isOnline) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            cihazAd,
            style: theme.textTheme.headlineSmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Row(
          children: [
            Icon(
              Icons.circle,
              color: isOnline ? Colors.greenAccent : theme.colorScheme.error,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              isOnline ? 'ONLINE' : 'OFFLINE',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isOnline ? Colors.greenAccent : theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Sensör göstergelerini (Sıcaklık, Nem) içeren satırı oluşturan yardımcı metot
  Widget _buildSensorGostergeleri(ThemeData theme, Cihaz cihaz) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildSensorGosterge(
          icon: Icons.thermostat,
          deger: '${cihaz.sicaklik.toStringAsFixed(1)} °C',
          label: 'Sıcaklık',
          theme: theme,
          color: theme.colorScheme.primary,
        ),
        _buildSensorGosterge(
          icon: Icons.water_drop_outlined,
          deger: '${cihaz.nem.toStringAsFixed(1)} %',
          label: 'Nem Oranı',
          theme: theme,
          color: theme.colorScheme.secondary,
        ),
      ],
    );
  }

  // Tek bir sensör göstergesi oluşturan yardımcı metot
  Widget _buildSensorGosterge({
    required IconData icon,
    required String deger,
    required String label,
    required ThemeData theme,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          deger,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
