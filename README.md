# Focus: Study Mate

Ücretsiz, oyunlaştırılmış bir pomodoro / odaklanma uygulaması. Çalıştıkça dünyan büyür: bahçene ağaç diker, şehirler keşfeder, akvaryumunu doldurursun.

> **Durum:** 2. aşama (MVP). Zamanlayıcı, 7 tema, level/kilit sistemi, yerel kayıt ve istatistik hazır. Hesap, sunucu, karakter, sosyal ve gelir aşamaları sırada (bkz. [docs/ROADMAP.md](docs/ROADMAP.md)).

## Kurulum (macOS)

1. Flutter 3.50+ kur: <https://docs.flutter.dev/get-started/install/macos>
2. iOS için Xcode + CocoaPods, Android için Android Studio kur. `flutter doctor` ile kontrol et.
3. Projeyi çalıştır:

```bash
flutter pub get
flutter run
```

Kod üretimi (`*.g.dart`, `lib/l10n/generated/`) repoda hazır gelir. Veritabanı tablolarını veya ARB dosyalarını değiştirirsen yeniden üret:

```bash
dart run build_runner build
flutter gen-l10n
```

## Test

```bash
flutter analyze
flutter test
```

## Mimari

Özellik bazlı (feature-first) klasörler, her özellikte katmanlar:

```
lib/
  core/            tema, provider'lar (prefs, db, saat), l10n yardımcıları
  data/            Drift (SQLite) veritabanı
  l10n/            app_tr.arb, app_en.arb (+ generated/)
  features/
    timer/         domain (saf pomodoro motoru), application (kontrolcü), data (bildirim), presentation
    catalog/       tema/level modelleri + kaynak (şimdi JSON asset, sonra Firestore)
    progress/      kilit kuralları (saf) + ilerleme servisi (coin, fidan, solma)
    stats/         saf istatistik hesapları + ekran
    world/         dünya sahneleri: domain (sahne durumu, izometrik ızgara, saf hareket
                   fonksiyonları), application (görsel yükleme, ortam sesi), presentation
                   (sahne kabuğu + tema türüne göre renderer: isoGrid, space, underwater)
    onboarding/    tema seçimi
    settings/      süreler, görünüm, dil
assets/catalog/catalog.json   7 tema × 8 level + sahne yerleşimleri (kod dışında, uzaktan güncellenebilir)
assets/worlds/<tema>/         sahne görselleri (yoksa emoji / kodla çizim), bkz. assets/worlds/README.md
shaders/water_edge.frag       su altı kenar dalgası ve ışık deseni
```

- **Durum yönetimi:** Riverpod 3 (`Notifier`, `FutureProvider`)
- **Yönlendirme:** go_router (alt sekmeler `StatefulShellRoute`)
- **Zaman:** Süre hiçbir zaman sayaçla tutulmaz. Başlangıç, duraklatma ve bitiş zaman damgalarından hesaplanır (`features/timer/domain/pomodoro.dart`). Uygulama arka plana atılsa ya da kapatılsa bile süre doğru kalır. Çalışan seans yeniden açılışta geri yüklenir.
- **Coin:** Ekleme yapılan bir defter (ledger), bakiye toplamla hesaplanır. 3. aşamada sunucuyla eşleştirilecek.
- **Test edilebilirlik:** Saat, veritabanı, katalog kaynağı ve bildirimler provider ile enjekte edilir. Testlerde sahte saat ve bellek içi veritabanı kullanılır.
- **Gizli anahtar yok.** Firebase yapılandırması 3. aşamada ortam bazlı dosyalarla gelecek, repoya girmeyecek.

## Oyun kuralları (MVP)

| Kural | Değer |
|---|---|
| Varsayılan süreler | 25 / 5 / 15 dk, her 4 odakta bir uzun mola |
| Ödül | Odak dakikası başına 1 coin; tamamlanan her odak seansı 1 fidan (dünyada bir öğe: bina, canlı, ağaç…) |
| Duraklatma | Seans başına 2 kez. 5 dk'dan uzun mola = vazgeçme |
| Vazgeçme cezası | İlk 10 sn'de vazgeçmek serbest. Sonrasında en yeni fidan solar ve bir sonraki tamamlanan seansla geri canlanır |
| Level kilidi | Temada yeterli dakika **veya** coin ile açılır (reklam 6. aşamada) |

Bu değerler `TimerConfig`, `ProgressRules` ve `catalog.json` içinde tek yerde tutulur.
