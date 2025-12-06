
import 'package:flutter/material.dart';
import 'package:myapp/widgets/cihaz_kart.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Simülasyon için örnek cihaz ID'leri
    final List<String> cihazIdleri = [
      'cihaz_001',
      'cihaz_002',
      'cihaz_003',
      'cihaz_004',
    ];

    return Scaffold(
      body: ListView.builder(
        itemCount: cihazIdleri.length,
        itemBuilder: (context, index) {
          return CihazKart(cihazId: cihazIdleri[index]);
        },
      ),
    );
  }
}
