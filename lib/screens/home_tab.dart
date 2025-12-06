
import 'package:flutter/material.dart';
import 'package:myapp/models/cihaz_model.dart';
import 'package:myapp/services/firebase_service.dart';
import 'package:myapp/theme/app_theme.dart';
import 'package:myapp/widgets/cihaz_kart.dart';

class HomeTab extends StatelessWidget {
  final FirebaseService _firebaseService = FirebaseService();

  HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<List<Cihaz>>(
      stream: _firebaseService.getCihazlarStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Veri alınırken bir hata oluştu!\n${snapshot.error}',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.errorColor),
              textAlign: TextAlign.center,
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'Gösterilecek cihaz bulunamadı.',
              style: theme.textTheme.headlineMedium,
            ),
          );
        }

        final cihazlar = snapshot.data!;
        final onlineCihazSayisi = cihazlar.where((c) => c.isOnline).length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cihaz Durumları',
                    style: theme.textTheme.headlineMedium,
                  ),
                  Chip(
                    backgroundColor: AppTheme.successColor.withOpacity(0.8),
                    label: Text(
                      '$onlineCihazSayisi / ${cihazlar.length} ONLINE',
                      style: theme.textTheme.labelLarge?.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    avatar: const Icon(Icons.wifi, color: Colors.black, size: 18),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: cihazlar.length,
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                itemBuilder: (context, index) {
                  final cihaz = cihazlar[index];
                  return CihazKart(cihaz: cihaz);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
