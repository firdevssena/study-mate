# Üretilecek / bulunacak görseller

Tümü ücretsiz ve ticari kullanıma açık olmalı (CC0, MIT, OFL). CC-BY-SA, GPL ve "yalnızca kişisel kullanım" lisanslı içerik **kullanılmaz**. Her kaynağın lisansı `assets/LICENSES.md` dosyasına yazılacak.

## Kaynaklar
| Kaynak | Lisans | Ne için |
|---|---|---|
| Kenney.nl | CC0 | Ağaçlar, deniz canlıları, binalar, uzay, hayvanlar, arayüz parçaları |
| OpenGameArt.org (yalnızca CC0 filtresi) | CC0 | Eksik kalan öğeler, arka planlar |
| Phosphor Icons | MIT | Arayüz ikonları |
| Natural Earth (naturalearthdata.com) | Kamu malı | Dünya Turu haritası: kıyılar, sınırlar, nehirler, göller, çöller, dağlar (`tool/build_world_map.py` ile `assets/worlds/countries/map.json` üretilir) |
| Kendi çizimimiz (SVG / Rive) | Bizim | Karakter ve katmanları, mekân sahneleri |

## Liste

### Karakter (4. aşama, kendi çizimimiz, katmanlı, aynı tuval boyutu)
- Gövde: oturan poz, 4 ten rengi
- Saç: 8 model × renk (renk kodla değiştirilir)
- Kıyafet: 8 üst
- Aksesuar: gözlük, kulaklık, şapka, atkı, saç tokası, kalem (bir kısmı kilitli)
- Animasyon: yazı yazma/okuma döngüsü (Rive state machine: `idle`, `studying`, `break`)

### Sahne ve mekânlar
- Masa + sandalye + lamba (tek set)
- Kafe (başlangıç), ev odası, kütüphane
- Şehir mekânları: İstanbul, Paris, Roma, Tokyo, Kahire, New York, Rio, Sidney (pencere manzarası olarak)

### Temalar (her biri 8 öğe, her öğe için "büyüme" aşamaları: tohum / genç / tam + "solmuş" hâli)
- Meyve Bahçesi: elma, portakal, kiraz, armut, şeftali, limon, mango, hindistan cevizi + bahçe zemini
- Ülkeler: 8 şehir simgesi + harita arka planı
- Akvaryum: 8 canlı + akvaryum arka planı
- Uzay İstasyonu: 8 öğe + uzay arka planı
- Kasaba Kur: 8 bina + zemin (dosya adları ve ölçüler: `assets/worlds/README.md`)
- Hayvan Barınağı: 8 hayvan + barınak arka planı
- Mevsimler: 8 manzara

### Mağaza ve uygulama
- Uygulama ikonu (1024×1024, köşesiz), Android adaptive icon (ön + arka plan)
- Splash
- Mağaza ekran görüntüleri (6.9" iPhone, 13" iPad, Android telefon)
- Play Store öne çıkan görsel (1024×500)

### Dünya sahneleri (izometrik)
- Açı: 2:1 izometrik, karo 128 × 64 birim. Kenney izometrik setleriyle uyumlu.
- Her tema `assets/worlds/<tema>/` altında; yerleşim `catalog.json` içindeki `scene` (ızgara, zemin, süsler, yürüyenler) ve level'ların `tile` / `sprite` alanlarında.
- Görsel yoksa emoji yedeği çizilir, uygulama görselsiz de çalışır.
- Temanın `sceneType` alanı sahne türünü seçer: `isoGrid` (Kasaba ve diğerleri), `space` (Uzay İstasyonu), `underwater` (Akvaryum). Serbest sahnelerde (uzay, su altı) konum ve hareket level'ın `place` alanında tutulur (`motion`, `orbit`, `zone`, `size`, `seed`).
- Ortam sesleri (`assets/audio/`) de CC0 olmalı (ör. freesound.org CC0 filtresi, Kenney).
- Yapay zekâ ile üretilmiş görseller (Midjourney, DALL·E vb.) CC0 değildir; kullanılacaksa önce bu dosyadaki lisans kuralı güncellenmeli.
