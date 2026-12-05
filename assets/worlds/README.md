# Dünya görselleri

Her temanın görselleri `assets/worlds/<tema>/` altında durur (ör. `assets/worlds/town/`). Dosya adları `assets/catalog/catalog.json` içindeki `sprite` alanlarından gelir. **Bir dosya yoksa uygulama o öğeyi emoji ile çizer**, yani görseller tek tek eklenebilir.

Yeni klasörü `pubspec.yaml` içindeki `flutter > assets` listesine eklemeyi unutma.

## Ölçü ve açı
- 2:1 izometrik (Kenney izometrik setleriyle aynı açı). Karo: 128 × 64 birim (`scene.tile`).
- PNG, şeffaf arka plan, @1x için 256 px genişlik önerilir (yakınlaştırmada keskin kalsın).
- Bina ve süsler **alttan ortalanır**; görselin alt kenarı zemine değer, gölge görselin içinde kalır.
- Zemin karoları (`ground_grass`, `path`, `water`) karo genişliğinde çizilir, alt köşesi karonun alt köşesine oturur.

## Kasaba Kur (`assets/worlds/town/`)
| Dosya | Ne |
|---|---|
| `house.png`, `bakery.png`, `library.png`, `park.png`, `school.png`, `market.png`, `tower.png`, `stadium.png` | Tamamlanmış binalar |
| `<bina>_foundation.png` | İnşaat: temel (tohum aşaması) |
| `<bina>_half.png` | İnşaat: yarım, iskeleli (genç aşama) |
| `<bina>_wilted.png` | Solmuş / harap hâli (yoksa gri tonlu çizilir) |
| `plot_locked.png` | Kilitli arsa tabelası |
| `ground_grass.png`, `path.png`, `water.png` | Zemin karoları |
| `tree.png`, `pine.png`, `fence.png`, `flowers.png`, `dock.png`, `rock.png` | Süsler |
| `kennel.png` | Köpek kulübesi |

Ortam canlıları `assets/worlds/town/ambient/` altında: `villager`, `villager_2`, `villager_3`, `dog`, `cat`, `hen`, `chick`, `duck`, `bird`, `baker`, `child_bike` (sola bakan, alttan ortalı). Yürürken istenirse `<ad>_walk.png`: yan yana 4 kare.

## Uzay İstasyonu (`assets/worlds/space_station/`)
Serbest sahne (ızgara yok), tuval 1000 × 1100 birim. Görseller **ortalanarak** çizilir, genişlik `place.size` ile belirlenir.

| Dosya | Ne |
|---|---|
| `module.png`, `rocket.png`, `moon.png`, `mars.png`, `saturn.png`, `comet.png`, `star.png`, `galaxy.png` | Tamamlanmış hâller |
| `<öğe>_foundation.png` / `<öğe>_half.png` | Gezegende toz bulutu / yarı saydam; modül ve roketde iskelet / yarım |
| `<öğe>_wilted.png` | Sönük hâl (yoksa gri tonlu çizilir) |

Görsel yoksa her öğe kodla çizilir (istasyon, gezegenler, galaksi, kuyruklu yıldız).

Ortam canlıları (seviye değil) `assets/worlds/space_station/ambient/` altında: `astronaut`, `drone`, `satellite`, `asteroid_1`…`asteroid_3`, `ufo`, `space_whale`. Astronot el sallama için `astronaut_wave.png` (yan yana 4 kare). Asteroitler görsel yokken kodla çizilir.

## Akvaryum (`assets/worlds/aquarium/`)
Serbest sahne, tuval 1000 × 1100 birim. Canlılar **sola bakar** (yandan görünüm); sağa yüzerken uygulama aynalar.

| Dosya | Ne |
|---|---|
| `goldfish.png`, `tropical.png`, `blowfish.png`, `shrimp.png`, `crab.png`, `octopus.png`, `turtle.png`, `dolphin.png` | Canlılar |
| `<canlı>_foundation.png` / `<canlı>_half.png` | Yumurta / yavru |
| `<canlı>_wilted.png` | Solgun, saklanan hâl |
| `plot_locked.png` | Kilitli istiridye |

Ortam canlıları (seviye değil) `assets/worlds/aquarium/ambient/` altında: `school_fish` (tek balık; sürüyü kod kurar), `jellyfish`, `clownfish`, `seahorse`, `ray`, `starfish`, `urchin`. Nabız ve kanat için `jellyfish_swim.png`, `ray_swim.png` (yan yana 4 kare). Deniz atı, vatoz ve kestane görsel yokken kodla çizilir. Anemon kodla çizilen bir süstür.

## Hayvanat Bahçesi (`assets/worlds/zoo/`)
Park sahnesi, tuval 1600 × 1100. Hayvanlar 3/4 yandan, **sola bakar**.

| Dosya | Ne |
|---|---|
| `rabbit.png`, `penguin.png`, `flamingo.png`, `zebra.png`, `giraffe.png`, `elephant.png`, `lion.png`, `panda.png` | Yetişkin hayvanlar |
| `<hayvan>_wilted.png` | Uyuyan hâl (yoksa gri tonlu çizilir) |

Ortam canlıları (seviye değil) `assets/worlds/zoo/ambient/` altında: `duck`, `peacock`, `squirrel`, `bird`, `butterfly`, `turtle`, `keeper`. İsteğe bağlı `<ad>_walk.png` (4 kare). Dokunma sesleri `assets/audio/ambient/` altında, yalnızca Ortam sesi açıkken çalar.

## Meyve Bahçesi (`assets/worlds/fruit_garden/`)
Bahçe sahnesi, tuval 2800 × 1100 (soldan sağa ılıman, Akdeniz, tropik). Ağaçlar şimdilik kodla çiziliyor; mevsim ve olgunluk hâlleri de kodda.

## Dünya Turu (`assets/worlds/countries/`)
Harita tuvali 2400 × 1350 (eşdikdörtgen; enlem 75°K … 58°G). Şehir iğneleri enlem/boylamdan yerleşir.

| Dosya | Ne |
|---|---|
| `plane.png` | Haritadaki uçak (kuzeydoğuya bakan) |
| `map.png` | İsteğe bağlı: elle çizilmiş harita (şimdilik kodla çiziliyor) |

Şehir sahneleri (`lib/features/world/presentation/tour/city_screen.dart`) şimdilik kodla çiziliyor. Damgalarda şehir adı ve tarih kodla yazılır.

## Ortam sesleri (`assets/audio/`)
`space_hum.mp3`, `underwater.mp3`, `park.mp3`, `orchard.mp3`, `world_tour.mp3`; şehirler için `cities/<şehir>.mp3`: kesintisiz döngü olacak şekilde kesilmiş, CC0. Dosya yoksa uygulama sessiz çalışır. Ayarlar > "Ortam sesi" ile açılır (varsayılan kapalı).

Lisans kuralları için bkz. `docs/ASSETS.md`. Her kaynak `assets/LICENSES.md` dosyasına yazılır.
