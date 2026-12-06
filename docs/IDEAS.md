# Fikir havuzu

Yol haritasındaki aşamalara ek olarak uygulamaya değer katabilecek fikirler. Henüz hiçbiri kesinleşmedi; seçilenler [ROADMAP.md](ROADMAP.md) içindeki ilgili aşamaya taşınır.

> **İlke:** Dünyalar görsel olarak çok ilerledi, ama uygulamayı yayınlanabilir yapan kısımlar (hesap, senkronizasyon, sosyal, gelir) henüz başlamadı. Yeni özellik eklemeden önce önceliği bunlara veriyoruz.

## 1. Hızlı kazançlar (küçük iş, büyük etki)
- [ ] **Günlük hedef:** "Bugün 60 dk" gibi bir hedef ve dolan bir halka. Seriyle birlikte en güçlü geri dönme sebebi.
- [ ] **Seans etiketi:** Seansa "Matematik", "İngilizce" gibi bir ders etiketi; istatistikte ders bazlı dağılım.
- [ ] **Ana ekran widget'ı ve Canlı Etkinlik:** iOS'ta kilit ekranında ve Dynamic Island'da geri sayım, Android'de kalıcı bildirim.
- [ ] **Odak sesleri:** Yağmur, kafe uğultusu, şömine gibi sesler, seçilen mekâna göre (ücretsiz CC0 sesler).
- [ ] **Seri koruyucu:** Coin ile alınan "1 günlük mola hakkı", seri kaybını yumuşatır.

## 2. Oyunlaştırmayı derinleştirme
- [ ] **Başarımlar / rozetler:** "İlk 10 saat", "7 günlük seri", "Gece kuşu", "Tüm meyveler". Pasaportla bağlantılı.
- [ ] **Haftalık özet kartı:** "Bu hafta 6 saat çalıştın, 12 ağaç diktin". Instagram hikâyesi boyutunda, paylaşılabilir.
- [ ] **Nadir sürprizler:** Seans sonunda küçük bir ihtimalle "altın elma" ya da nadir bir balık.

## 3. Sosyal (asıl fark yaratacak kısım)
- [ ] **Çalışma odası:** Arkadaşlar aynı anda başlar, herkesin karakteri aynı sahnede masasında oturur. Biri vazgeçerse herkesin fidanı solar. Uygulamanın imza özelliği olabilir.
- [ ] **Ortak bahçe:** Arkadaş grubunun birlikte büyüttüğü bir dünya.
- [ ] **Okul / sınıf grupları:** "YKS 2027" gibi gruplar ve grup sıralaması. Öğrenci kitlesinde büyümenin ana kanalı.

## 4. Öğrenciye özel
- [ ] **Sınav geri sayımı:** "YKS'ye 182 gün" ve buna göre önerilen günlük süre.
- [ ] **Odak modu:** iOS Ekran Süresi (Screen Time API) ile seans sırasında seçili uygulamaları kilitleme. Teknik olarak zor ama çok değerli.

## Önerilen sıra
1. **Şimdi:** 3. aşama, yani hesap, senkronizasyon ve sunucu doğrulaması. Sosyal ve sıralama bunsuz olmaz.
2. **Aynı sırada küçük işler:** günlük hedef, ders etiketi, Canlı Etkinlik.
3. **Sonra:** sosyal özellikler ve çalışma odası.
4. **En son:** gelir ve yayın. Google Play'in zorunlu kapalı testini (12 test kullanıcısı, 14 gün) erken başlatıp geliştirmeyle paralel yürütmek.

## 3. aşama için açık sorular
- Firebase proje kimliği (project ID)
- Apple Developer hesabı aktif mi?
- Kalıcı uygulama kimliği (ör. `com.firdevssena.studymate`)
- Cloud Functions için Firebase Blaze planı (1 $ bütçe uyarısıyla) uygun mu?
