Proje: Endüstriyel IoT Takip ve Yönetim Platformu - Teknik Tasarım Dokümanı (v2.0)
1. Projeye Genel Bakış
Bu proje, sahadaki LoRa tabanlı endüstriyel sensör ağlarından (Mesh/P2P) gelen verilerin izlenmesi, analiz edilmesi ve uç birimlerin uzaktan yönetilmesi için geliştirilmiş kapsamlı bir mobil uygulamadır.

Sistem; Fiziksel Katman (Sensörler & Gateway), Bulut Katmanı (Firebase & Backend Bridge) ve Uygulama Katmanı (Flutter Mobile App) olmak üzere uçtan uca (end-to-end) bir yapıya sahiptir.

Temel Hedefler:

Gerçek Zamanlı İzleme: Sensör verilerinin milisaniyeler mertebesinde gecikmeyle görselleştirilmesi.

Tam İzlenebilirlik (Traceability): Sistemdeki her olayın (veri akışı, hata, komut) detaylı loglanması.

Güvenlik: Yetkisiz erişimin engellenmesi ve veri bütünlüğünün korunması.

Etkileşim: Sahadaki cihazlara uzaktan komut (Kapat/Aç, Reset) gönderilmesi ve ACK (Onay) takibi.

2. Sistem Mimarisi ve Veri Akışı
Veri akışı tek yönlü değil, çift yönlüdür (Read/Write).

Saha (Field): LoRa Node'lar veriyi şifreli olarak Gateway'e iletir.

Köprü (Bridge): Gateway (ESP32 + Python Script), gelen veriyi çözer ve Firebase Realtime Database'e yazar.

Bulut (Cloud): Firebase, veriyi tutar ve değişiklikleri dinleyen istemcilere (App) anlık Stream olarak basar.

Uygulama (App): Kullanıcı veriyi görür veya komut gönderir. Komut Firebase'e yazılır, Gateway bunu okur ve LoRa ağına iletir.

3. Veritabanı Yapısı (Firebase NoSQL)
Veritabanı, performans ve loglama ihtiyaçlarına göre 3 ana düğüme ayrılmıştır.

A. cihazlar_anlik/{cihazId} (Dashboard Beslemesi)
Cihazların sadece en son durumunu tutar. Dashboard burayı dinler.

JSON

{
  "cihaz_01": {
    "ad": "Fırın Sıcaklık Sensörü",
    "tip": "SICAKLIK", // SICAKLIK, TITRESIM, ENERJI
    "lokasyon": "Hat-3",
    "is_online": true,
    "deger_birincil": 150.5, // Örn: Sıcaklık
    "deger_ikincil": 45.0,   // Örn: Nem
    "rssi": -85,             // Sinyal gücü
    "son_guncelleme": 1698421000500 // Timestamp
  }
}
B. sistem_loglari/{logId} (Log Ekranı Beslemesi)
Sistemdeki tüm tarihçeyi tutar. Log ekranı burayı dinler.

JSON

{
  "log_9921": {
    "timestamp": 1698421000500,
    "seviye": "HATA", // BILGI, UYARI, HATA, KOMUT_GIDEN, KOMUT_ACK
    "kaynak": "Cihaz_01",
    "mesaj": "Sıcaklık kritik eşiği (150°C) aştı!",
    "okundu": false
  }
}
C. cihaz_komutlari/{cihazId} (Komut Kuyruğu)
Uygulamanın cihaza gönderdiği emirler.

JSON

{
  "komut_id": "CMD_123",
  "aksiyon": "RÖLE_KAPAT",
  "gonderen_uid": "user_xyz",
  "timestamp": 1698421000600,
  "durum": "BEKLIYOR" // BEKLIYOR -> ILETILDI -> TAMAMLANDI
}
4. Uygulama Özellikleri ve Ekranlar
4.1. Kimlik Doğrulama (Auth Screen)
Firebase Authentication: E-posta/Şifre ile giriş.

Güvenlik: Giriş yapmamış kullanıcı veritabanını okuyamaz.

Özellik: "Beni Hatırla" seçeneği.

4.2. Dashboard (Ana Ekran)
Canlı Kartlar: cihazlar_anlik düğümünü dinleyen Grid veya Liste yapısı.

Durum Göstergeleri:

Online/Offline durumu için kart kenar rengi değişimi (Neon Yeşil / Gri).

Kritik değerde (Örn: >100°C) kartın yanıp sönmesi veya kırmızıya dönmesi.

Özet Bilgi: Toplam Cihaz Sayısı, Aktif Alarm Sayısı header'da gösterilir.

4.3. Gelişmiş Log Ekranı (Terminal View)
Canlı Akış: Matrix/Terminal tarzı, aşağıdan yukarı akan log listesi.

Görselleştirme:

HATA: Kırmızı arka plan/ikon.

UYARI: Sarı metin.

BİLGİ: Mavi/Beyaz metin.

BAŞARI (ACK): Yeşil metin.

Filtreleme: "Sadece Hataları Göster" veya "Cihaz_01 Logları" filtre butonları.

4.4. Cihaz Detay ve Kontrol Ekranı
Görselleştirme: syncfusion_flutter_gauges ile analog ibre görünümlü sıcaklık/basınç göstergeleri.

Grafik: Son 1 saatlik değişimi gösteren mini çizgi grafik (Opsiyonel: Loglardan türetilmiş).

Komut Paneli:

Büyük butonlar: SİSTEMİ DURDUR, RESETLE, ALARM SUSTUR.

Butona basıldığında cihaz_komutlarina yazar ve ACK (Onay) gelene kadar butonu "Yükleniyor" durumuna alır.

4.5. Ayarlar ve Profil
Tema: Aydınlık / Karanlık / Sistem.

Bildirimler: "Alarm bildirimlerini aç/kapat".

5. Teknik Gereksinimler ve Paketler
Flutter (pubspec.yaml):

firebase_core, firebase_auth, firebase_database: Backend iletişimi.

provider: State management (Tema ve Auth durumu).

intl: Tarih formatlama (Loglar için).

google_fonts: Tipografi (Oswald & Roboto).

syncfusion_flutter_gauges: Endüstriyel ibreler.

flutter_local_notifications (veya FCM): Alarm bildirimleri.

Tasarım (UI/UX):

Tema: Material 3 tabanlı.

Renk Paleti:

Primary: Colors.deepPurple (Marka rengi)

Alarm: Colors.redAccent

Online: Colors.greenAccent

Background (Dark): #121212 (Göz yormayan koyu gri).

6. Güvenlik ve Hata Yönetimi
Security Rules: Firebase tarafında;

.read: Sadece auth != null (Giriş yapmış kullanıcı).

.write: Sadece auth.token.admin === true (Opsiyonel: Sadece adminler komut atabilir).

Offline Persistence: FirebaseDatabase.instance.setPersistenceEnabled(true); aktif edilecek. İnternet kopsa bile uygulama son verilerle çalışmaya devam edecek.

Hata Yakalama: Veritabanı bağlantı hataları kullanıcıya şık bir "Bağlantı Koptu" barı ile bildirilecek (Snackbar).

7. Geliştirme Yol Haritası (Fazlar)
Faz 1 (Altyapı): Firebase projesinin açılması, Auth yapısının kurulması, JSON ağacının oluşturulması.

Faz 2 (UI İskeleti): Login, Dashboard ve Log ekranlarının sahte (dummy) verilerle kodlanması.

Faz 3 (Bağlantı): Gerçek Firebase verilerinin UI'a bağlanması (StreamBuilder entegrasyonu).

Faz 4 (Etkileşim): Komut gönderme butonlarının ve Log akışının aktif edilmesi.

Faz 5 (Test): Project IDX ve Heltec cihazları ile uçtan uca test.