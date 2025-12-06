
import 'package:flutter/material.dart';

enum LogSeviyesi {
  info,
  warning,
  error,
  success,
}

class SistemLog {
  final String id;
  final String mesaj;
  final DateTime zaman;
  final LogSeviyesi seviye;
  final String? cihazId;

  SistemLog({
    required this.id,
    required this.mesaj,
    required this.zaman,
    required this.seviye,
    this.cihazId,
  });

  // Log seviyesine göre renk döndüren yardımcı metot
  Color get renk {
    switch (seviye) {
      case LogSeviyesi.info:
        return Colors.blue.shade300;
      case LogSeviyesi.warning:
        return Colors.orange.shade400;
      case LogSeviyesi.error:
        return Colors.red.shade400;
      case LogSeviyesi.success:
        return Colors.green.shade400;
      default:
        return Colors.grey;
    }
  }

    // Log seviyesine göre ikon döndüren yardımcı metot
  IconData get ikon {
    switch (seviye) {
      case LogSeviyesi.info:
        return Icons.info_outline_rounded;
      case LogSeviyesi.warning:
        return Icons.warning_amber_rounded;
      case LogSeviyesi.error:
        return Icons.error_outline_rounded;
      case LogSeviyesi.success:
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.low_priority_rounded;
    }
  }


  factory SistemLog.fromMap(String id, Map<String, dynamic> map) {
    return SistemLog(
      id: id,
      mesaj: map['mesaj'] ?? 'Mesaj yok',
      zaman: DateTime.tryParse(map['zaman'] ?? '') ?? DateTime.now(),
      cihazId: map['cihazId'],
      seviye: _parseLogSeviyesi(map['seviye'] ?? 'info'),
    );
  }

  static LogSeviyesi _parseLogSeviyesi(String seviyeStr) {
    return LogSeviyesi.values.firstWhere(
      (e) => e.toString().split('.').last == seviyeStr.toLowerCase(),
      orElse: () => LogSeviyesi.info,
    );
  }
}
