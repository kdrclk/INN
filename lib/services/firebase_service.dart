
import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:myapp/models/cihaz_model.dart';

class FirebaseService {
  final DatabaseReference _databaseReference = FirebaseDatabase.instance.refFromURL("https://inn-92030396-9cfdb-default-rtdb.firebaseio.com/");

  // Cihazların anlık durumunu bir Stream olarak döndüren method
  Stream<List<Cihaz>> getCihazlarStream() {
    final cihazlarStream = _databaseReference.child('cihazlar_anlik').onValue;

    return cihazlarStream.map((event) {
      if (event.snapshot.value == null) {
        return <Cihaz>[];
      }

      final Map<String, dynamic> cihazlarMap = Map<String, dynamic>.from(event.snapshot.value as Map);
      
      // `Cihaz.fromJson` `Cihaz.fromMap` olarak düzeltildi ve `map` operatörüne tip bilgisi eklendi
      final List<Cihaz> cihazListesi = cihazlarMap.entries.map<Cihaz>((entry) {
        return Cihaz.fromMap(entry.key, Map<String, dynamic>.from(entry.value));
      }).toList();

      cihazListesi.sort((a, b) => a.ad.compareTo(b.ad));

      return cihazListesi;
    }).handleError((error) {
      print("Hata oluştu: $error");
      return <Cihaz>[];
    });
  }

  // Belirli bir cihaza komut göndermek için örnek bir method
  Future<void> cihazaKomutGonder(String cihazId, String komut) async {
    try {
      final komutRef = _databaseReference.child('cihaz_komutlari/$cihazId');
      await komutRef.set({
        'komut': komut,
        'timestamp': ServerValue.timestamp, // Firebase server zamanı
      });
      print('$cihazId için "$komut" komutu gönderildi.');
    } catch (e) {
      print('Komut gönderme hatası: $e');
      throw Exception('Komut gönderilemedi.');
    }
  }
}
