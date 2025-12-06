
import 'package:firebase_database/firebase_database.dart';

class Cihaz {
  final String id;
  String ad;
  double anlikDebus;
  double nem;
  double sicaklik;
  String cihazDurumu;
  int sinyalGucu;
  DateTime sonGuncelleme;

  Cihaz({
    required this.id,
    required this.ad,
    required this.anlikDebus,
    required this.nem,
    required this.sicaklik,
    required this.cihazDurumu,
    required this.sinyalGucu,
    required this.sonGuncelleme,
  });

  bool get isOnline {
    // Son güncelleme 5 dakikadan daha yeniyse cihaz online kabul edilir
    return DateTime.now().difference(sonGuncelleme).inMinutes < 5;
  }

  factory Cihaz.fromMap(String id, Map<String, dynamic> map) {
    return Cihaz(
      id: id,
      ad: map['ad'] ?? 'Bilinmeyen Cihaz',
      anlikDebus: (map['anlik_debus'] ?? 0.0).toDouble(),
      nem: (map['anlik_nem'] ?? 0.0).toDouble(),
      sicaklik: (map['anlik_sicaklik'] ?? 0.0).toDouble(),
      cihazDurumu: map['cihaz_durumu'] ?? 'Bilinmiyor',
      sinyalGucu: (map['sinyal_gucu'] ?? -100).toInt(),
      // Firebase'den gelen tarih string'ini DateTime nesnesine çevir
      sonGuncelleme: DateTime.tryParse(map['son_guncelleme'] ?? '') ?? DateTime.now(),
    );
  }

  // StreamBuilder için yardımcı fabrika metodu
  factory Cihaz.fromSnapshot(DataSnapshot snapshot) {
    final map = Map<String, dynamic>.from(snapshot.value as Map);
    return Cihaz.fromMap(snapshot.key!, map);
  }
}
