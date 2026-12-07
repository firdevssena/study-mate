# Görsel ve veri lisansları

Uygulamadaki hazır içeriklerin hepsi ticari kullanıma açıktır.

| İçerik | Kaynak | Lisans |
|---|---|---|
| `assets/worlds/town/{house,bakery,library,market,school,park,tower,stadium}.png` | Kendi üretimimiz (`tool/make_town.py` Blender ile, `tool/pack_town.py`) | Bizim |
| `assets/worlds/town/*` (ağaçlar, çit, kaya, çiçek, tabela) | Kenney — Nature Kit, Mini Forest (kenney.nl) | CC0 1.0 |
| `assets/worlds/zoo/{lion,elephant,giraffe,zebra,panda,penguin,flamingo,rabbit}.png` | Kendi üretimimiz (`tool/make_zoo.py` Blender ile, `tool/pack_zoo.py`) | Bizim |
| `assets/worlds/zoo/*` (diğer hayvanlar) | Kenney — Cube Pets (kenney.nl) | CC0 1.0 |
| `assets/worlds/zoo/ambient/mouse.png` | Kendi modelimiz, Cube Pets tarzında (`tool/make_animals.py`) | Bizim |
| Akvaryum canlıları (`crab.png` hariç), mercan, deniz kabuğu; hayvanat bahçesi ve kasaba ortam kuşları/hayvanları (ördek, tavuk, civciv, tavus kuşu, sincap, kelebek, kaplumbağa); uzay `module.png`, `drone`, `ufo`, `space_whale` | Kendi modelimiz (`tool/make_creatures.py`) | Bizim |
| `assets/worlds/countries/landmark_*.png`, `plane.png`; `assets/worlds/fruit_garden/{bucket,basket}.png` | Kendi modelimiz (`tool/make_props.py`) | Bizim |
| `assets/cafe/room.png`, `assets/cafe/people/*` (kafe odası ve oturan karakterler) | Kendi modelimiz (`tool/make_cafe.py`, `tool/pack_cafe.py`); kahve makinesi, bitkiler, tabureler ve kitaplık Kenney — Furniture Kit (CC0) | Bizim + CC0 1.0 |
| `assets/cabin/*` (business class kabin ve pencere maskesi) | Kendi modelimiz (`tool/make_cabin.py`) | Bizim |
| `assets/wardrobe/*` (giydirilebilir karakter katmanları: ten, saç, kıyafet, aksesuar) | Kendi modelimiz (`tool/make_wardrobe.py`, `tool/pack_wardrobe.py`) | Bizim |
| `assets/audio/rooms/*` (kabin ve kafe ortam sesleri) | Kendi üretimimiz (`tool/make_ambience.py`; sentezlenmiş gürültü, macOS `say` sesleri) | Bizim |
| `assets/audio/rooms/announce/*` (kabin anonsları, kurgusal havayolu) | Kendi üretimimiz (`tool/make_announcements.py`; sentezlenmiş gong, Google AI Studio Gemini 3.8 Flash TTS ile üretilen ses, "Sulafat") | Bizim |
| `assets/audio/focus/*` (odak sesleri: yağmur, orman, okyanus, piyano, lo-fi…) | Kendi üretimimiz (`tool/make_focus_sounds.py`; numpy ile sentezlenmiş döngüler) | Bizim |
| `assets/branding/*`, uygulama ikonu ve açılış logosu | Kendi tasarımımız: yapraklı kronometre (`tool/make_icon.py`) | Bizim |
| `assets/worlds/fruit_garden/{sign,sprout}.png` | Kenney — Nature Kit (kenney.nl) | CC0 1.0 |
| `assets/worlds/aquarium/crab.png`, `town/ambient/{cat,dog,bird}.png` | Kenney — Cube Pets (kenney.nl) | CC0 1.0 |
| `assets/worlds/aquarium/{goldfish,tropical}{,_swim}.png`, `aquarium/ambient/` balıkları (palyaço, cerrah, melek, Mağribi idolü, mandarin, beta, disk, neon tetra, aslan, kelebek, papağan, koi, sardalya) | Kendi üretimimiz (`tool/make_fish.py` Blender ile, `tool/pack_fish.py`) | Bizim |
| `assets/worlds/fruit_garden/tree_*.png` (meyve ağaçları, her mevsim) | Ağaç ve saksı modelleri: Poly Haven — `tree_small_02`, `planter_pot_clay`, `food_apple_01` (polyhaven.com); meyveler, mevsim renkleri ve çizim kendi üretimimiz (`tool/make_orchard.py`, `tool/pack_orchard.py`) | CC0 1.0 |
| `assets/worlds/space_station/ambient/asteroid_*.png` | Kenney — Space Kit (kenney.nl) | CC0 1.0 |
| `assets/worlds/zoo/{tree,pine,flowers}.png` | Kenney — Nature Kit (kenney.nl) | CC0 1.0 |
| `town/ambient/{villager,villager_2,villager_3,baker,child_bike}*.png`, `zoo/ambient/keeper*.png` | Kenney — Toon Characters 1 (kenney.nl), `tool/build_people.py` | CC0 1.0 |
| `assets/worlds/space_station/*` (roket, astronot, uydu anteni) | Kenney — Space Kit (kenney.nl) | CC0 1.0 |
| `assets/cafe/*` (kitaplık, saksı, lamba, kahve makinesi) | Kenney — Furniture Kit (kenney.nl) | CC0 1.0 |
| `assets/avatars/*` (karakterler) | Kenney — Toon Characters 1 (kenney.nl) | CC0 1.0 |
| `assets/worlds/countries/map.json` | Natural Earth (naturalearthdata.com) | Kamu malı |
| Şehir manzaraları, harita çizimi, damgalar | Kendi kod çizimimiz | Bizim |

Kenney modelleri 3D'den 2D'ye `tool/build_sprites.py` (Blender) ile, avatarlar `tool/build_avatars.py` ile üretildi. Renkler uygulamanın paletine göre değiştirildi. CC0 atıf gerektirmez; yine de teşekkür olarak Kenney'yi uygulamanın "Hakkında" bölümünde anabiliriz.
