# Görsel ve veri lisansları

Uygulamadaki hazır içeriklerin hepsi ticari kullanıma açıktır.

| İçerik | Kaynak | Lisans |
|---|---|---|
| `assets/worlds/town/{house,bakery,library,market,school,park,tower,stadium}.png` | Kendi üretimimiz (`tool/make_town.py` Blender ile, `tool/pack_town.py`) | Bizim |
| `assets/worlds/town/{tree,pine,flowers,rock,fence,kennel,dock,ground_grass,path,water}.png` | Kendi üretimimiz (`tool/make_town_decos.py` Blender ile, `tool/pack_town.py`) | Bizim |
| `assets/worlds/zoo/{lion,elephant,giraffe,zebra,panda,penguin,flamingo,rabbit}.png` | Kendi üretimimiz (`tool/make_zoo.py` Blender ile, `tool/pack_zoo.py`) | Bizim |
| Akvaryum yengeç, ahtapot, kaplumbağa, balon balığı, yunus, karides, mercan, deniz kabuğu | Kendi modelimiz (`tool/make_sea.py`) | Bizim |
| Hayvanat bahçesi ve kasaba ortam hayvanları (kedi, köpek, fare, sincap, kaplumbağa, ördek, kuş, kelebek, tavus kuşu, tavuk, civciv) | Kendi modelimiz (`tool/make_critters.py`, `tool/pack_critters.py`) | Bizim |
| `assets/worlds/zoo/{tree,pine,flowers}.png` | Kendi modelimiz (kasaba süsleri, `tool/make_town_decos.py`) | Bizim |
| Akvaryum ortam canlıları; uzay `drone`, `ufo`, `space_whale` | Kendi modelimiz (`tool/make_creatures.py`) | Bizim |
| `assets/worlds/countries/landmark_*.png`, `plane.png`; `assets/worlds/fruit_garden/{bucket,basket}.png` | Kendi modelimiz (`tool/make_props.py`) | Bizim |
| `assets/cafe/room.png`, `assets/cafe/people/*` (kafe odası ve oturan karakterler) | Kendi modelimiz (`tool/make_cafe.py`, `tool/pack_cafe.py`); kahve makinesi, bitkiler, tabureler ve kitaplık Kenney — Furniture Kit (CC0) | Bizim + CC0 1.0 |
| `assets/cabin/*` (business class kabin ve pencere maskesi) | Kendi modelimiz (`tool/make_cabin.py`) | Bizim |
| `assets/wardrobe/*` (giydirilebilir karakter katmanları: ten, saç, kıyafet, aksesuar) | Kendi modelimiz (`tool/make_wardrobe.py`, `tool/pack_wardrobe.py`) | Bizim |
| `assets/audio/rooms/*` (kabin ve kafe ortam sesleri) | Kendi üretimimiz (`tool/make_ambience.py`; tümü sentezlenmiş: gürültü, fincan sesleri ve kelimesiz mırıltı; kayıt ya da hazır konuşma sesi yok) | Bizim |
| `assets/audio/rooms/announce/*` (kabin anonsları, kurgusal havayolu) | Kendi üretimimiz (`tool/make_announcements.py`; sentezlenmiş gong, Google AI Studio Gemini 3.8 Flash TTS ile üretilen ses, "Sulafat") | Bizim |
| `assets/audio/focus/*` (piyano, lo-fi, uzay, su altı, kahverengi gürültü…) | Kendi üretimimiz (`tool/make_focus_sounds.py`; numpy ile sentezlenmiş döngüler) | Bizim |
| `assets/audio/focus/rain.m4a` | "Falling Rain SFX 1 2016-11-19" — valvalion, Wikimedia Commons (kırpılıp döngü yapıldı) | CC BY 3.0 |
| `assets/audio/focus/fire.m4a` | "Campfire sound ambience" — Glaneur de sons, Wikimedia Commons (kırpılıp döngü yapıldı) | CC BY 3.0 |
| `assets/audio/focus/ocean.m4a` | "Oceanwavescrushing" — Luftrum, Wikimedia Commons (döngü yapıldı) | CC BY 3.0 |
| `assets/audio/focus/forest.m4a` | "Réveil des oiseaux" — Joseph Sardin, Wikimedia Commons / BigSoundBank (döngü yapıldı) | CC0 |
| `assets/branding/*`, uygulama ikonu ve açılış logosu | Kendi tasarımımız: yapraklı kronometre (`tool/make_icon.py`) | Bizim |
| `assets/worlds/fruit_garden/{sign,sprout}.png` | Kendi modelimiz (`tool/make_critters.py`) | Bizim |
| `assets/worlds/aquarium/{goldfish,tropical}{,_swim}.png`, `aquarium/ambient/` balıkları (palyaço, cerrah, melek, Mağribi idolü, mandarin, beta, disk, neon tetra, aslan, kelebek, papağan, koi, sardalya) | Kendi üretimimiz (`tool/make_fish.py` Blender ile, `tool/pack_fish.py`) | Bizim |
| `assets/worlds/fruit_garden/tree_coconut{,_leaf}.png` (hindistancevizi palmiyesi) | Kendi modelimiz (`tool/make_palm.py`) | Bizim |
| `assets/worlds/fruit_garden/tree_*.png` (diğer meyve ağaçları, her mevsim) | Ağaç ve saksı modelleri: Poly Haven — `tree_small_02`, `planter_pot_clay`, `food_apple_01` (polyhaven.com); meyveler, mevsim renkleri ve çizim kendi üretimimiz (`tool/make_orchard.py`, `tool/pack_orchard.py`) | CC0 1.0 |
| `town/ambient/{villager,villager_2,villager_3,baker,child_bike}*.png`, `zoo/ambient/keeper*.png` | Kendi modelimiz (`tool/make_people.py`, `tool/pack_people.py`) | Bizim |
| `assets/worlds/space_station/*` (modül, roket, ay, Mars, Satürn, astronot, uydu, asteroitler) | Kendi modelimiz (`tool/make_space.py`) | Bizim |
| `assets/cafe/*` (kitaplık, saksı, lamba, kahve makinesi) | Kenney — Furniture Kit (kenney.nl) | CC0 1.0 |
| `assets/avatars/*` (karakterler) | Kenney — Toon Characters 1 (kenney.nl) | CC0 1.0 |
| `assets/worlds/countries/map.json` | Natural Earth (naturalearthdata.com) | Kamu malı |
| Şehir manzaraları, harita çizimi, damgalar | Kendi kod çizimimiz | Bizim |
| `assets/worlds/countries/world.jpg` | Natural Earth I Shaded Relief + Water (naturalearthdata.com), `tool/build_world_photo.py` ile Miller projeksiyonuna çevrildi | Kamu malı |

Kenney modelleri 3D'den 2D'ye `tool/build_sprites.py` (Blender) ile, avatarlar `tool/build_avatars.py` ile üretildi. Renkler uygulamanın paletine göre değiştirildi. CC0 atıf gerektirmez; yine de teşekkür olarak Kenney'yi uygulamanın "Hakkında" bölümünde anabiliriz.

CC BY sesler uygulamada Ayarlar → Hakkında → Ses kaynakları'nda gösterilir (`lib/features/settings/presentation/sound_credits.dart`). Yeni bir CC BY içerik eklenirse oraya da eklenmeli.
