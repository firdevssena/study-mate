# Yol haritası ve kararlar

## Kesinleşen kararlar
- Flutter + Firebase (Auth, Firestore, Realtime DB presence, Cloud Functions, FCM, Remote Config, App Check), Riverpod, Drift, Rive
- Misafir modu var. Giriş yapılınca yerel veri hesaba taşınır.
- 7 tema: Meyve Bahçesi, Ülkeler, Akvaryum, Uzay İstasyonu, Kasaba Kur, Hayvan Barınağı, Mevsimler
- Günde en fazla 5 ödüllü reklam. Seans sırasında asla reklam yok.
- 1 dk = 1 coin (sonra ayarlanacak)
- Çevrimdışı seanslar istatistiğe ve coin'e sayılır, **sıralamaya sayılmaz**
- Sıralamada takma ad + kendi karakteri. "Genel sıralamada görünme" seçeneği var.
- Yaş: 13+. Serbest metin + emoji + hazır mesaj sohbeti **yalnızca kabul edilmiş arkadaşlarla**
- Ortak seans / çalışma odası ilk sürümde var
- Bireysel geliştirici hesabı (Google Play: en az 12 test kullanıcısı ile 14 gün kapalı test)
- Görseller: ücretsiz, ticari kullanıma açık (CC0/MIT) kaynaklar + kendi çizdiğimiz SVG karakter (bkz. ASSETS.md)

## Aşamalar
1. ✅ Planlama
2. ✅ MVP: pomodoro, temalar, level/kilit, yerel kayıt, istatistik
3. ⏳ Hesap ve backend: misafir → Apple/Google/e-posta girişi, Firestore senkronizasyonu, `startSession`/`completeSession` Cloud Functions ile sunucu tarafı doğrulama, katalog Firestore'dan
4. Karakter ve mekân sistemi (kafe → şehir → ülke, reklamla 1 ülke + 1 şehir)
5. Sosyal: arkadaşlar, sohbet, emoji, canlı durum, sıralama, ortak seans, engelleme/şikâyet/filtre
6. Gelir: AdMob ödüllü reklam, RevenueCat ile coin paketleri ve reklamsız paket, ATT ve UMP onayı
7. Yayın hazırlığı: ikonlar, mağaza metinleri, gizlilik politikası (KVKK/GDPR), hesap silme, veri güvenliği formu, TestFlight / kapalı test

Ek özellik fikirleri ve önerilen öncelik sırası: [IDEAS.md](IDEAS.md)

## Bilinen sınırlamalar (MVP)
- Android'de bitiş bildirimi "inexact" planlanıyor, birkaç saniye gecikebilir (kesin alarm izni Play politikası gereği alınmadı). Uygulama içi süre her zaman kesin.
- Cihaz saatini ileri almak yerelde hile yapmayı mümkün kılıyor. Bu, 3. aşamadaki sunucu doğrulamasıyla kapanacak (sıralamaya yalnızca doğrulanmış seanslar girecek).
- Görseller emoji yer tutucu.
- Bundle/Application ID geçici: `app.studymate.study_mate`. Mağaza kaydından önce kesinleşecek.
