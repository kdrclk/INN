
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:myapp/models/cihaz_model.dart'; // Henüz oluşturulmadı, sonraki adımda eklenecek
import 'package:myapp/theme/app_theme.dart';

class CihazDetayScreen extends StatelessWidget {
  final String cihazId;

  // Sahte veri (mock data)
  final Map<String, dynamic> _mockDeviceData = {
    'anlik_debus': 78.5,
    'anlik_nem': 45.2,
    'anlik_sicaklik': 22.8,
    'cihaz_durumu': 'Çalışıyor',
    'sinyal_gucu': -65,
    'son_guncelleme': '2024-07-25 14:30:15',
  };

  CihazDetayScreen({super.key, required this.cihazId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detaylar: $cihazId'),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(context),
            const SizedBox(height: 24),
            _buildGaugeGrid(context),
            const SizedBox(height: 24),
            _buildCommandPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoItem(context, Icons.power_settings_new_rounded, 'Durum', _mockDeviceData['cihaz_durumu'] ?? 'Bilinmiyor', Colors.green),
            _buildInfoItem(context, Icons.signal_cellular_alt_rounded, 'Sinyal', '${_mockDeviceData['sinyal_gucu'] ?? 0} dBm', Colors.blue),
            _buildInfoItem(context, Icons.update_rounded, 'Son Veri', _mockDeviceData['son_guncelleme'].split(' ')[1] ?? '-', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 30, color: color),
        const SizedBox(height: 8),
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildGaugeGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildGauge(context, 'Sıcaklık', _mockDeviceData['anlik_sicaklik'] ?? 0.0, '°C', Colors.redAccent, 0, 50),
        _buildGauge(context, 'Nem', _mockDeviceData['anlik_nem'] ?? 0.0, '%', Colors.cyan, 0, 100),
        _buildGauge(context, 'Basınç', _mockDeviceData['anlik_debus'] ?? 0.0, 'kPa', Colors.purpleAccent, 0, 150),
      ],
    );
  }

  Widget _buildGauge(BuildContext context, String title, double value, String unit, Color pointerColor, double min, double max) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            Expanded(
              child: SfRadialGauge(
                axes: <RadialAxis>[
                  RadialAxis(
                    minimum: min,
                    maximum: max,
                    showLabels: false,
                    showTicks: false,
                    axisLineStyle: const AxisLineStyle(
                      thickness: 0.2,
                      cornerStyle: CornerStyle.bothCurve,
                      thicknessUnit: GaugeSizeUnit.factor,
                    ),
                    pointers: <GaugePointer>[
                      RangePointer(
                        value: value,
                        width: 0.2,
                        cornerStyle: CornerStyle.bothCurve,
                        sizeUnit: GaugeSizeUnit.factor,
                        color: pointerColor,
                      ),
                    ],
                    annotations: <GaugeAnnotation>[
                      GaugeAnnotation(
                        widget: Text(
                          '$value $unit',
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        angle: 90,
                        positionFactor: 0.5,
                      )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandPanel(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Komut Gönder',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_circle_fill_rounded),
              label: const Text('Cihazı Başlat'),
              onPressed: () { /* Komut gönderme fonksiyonu */ },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.stop_circle_rounded),
              label: const Text('Cihazı Durdur'),
              onPressed: () { /* Komut gönderme fonksiyonu */ },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Yeniden Başlat'),
              onPressed: () { /* Komut gönderme fonksiyonu */ },
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.primary,
                side: BorderSide(color: theme.colorScheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
