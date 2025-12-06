
import 'package:flutter/material.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.settings,
            size: 80,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'Ayarlar',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          Text(
            'Bu sayfa yakında eklenecektir.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
