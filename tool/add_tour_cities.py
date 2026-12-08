"""One-off: adds ten World Tour cities (all seven continents) to the
catalog and their texts to every ARB file, and re-prices the tour."""

import collections
import json
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LANGS = ['tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar', 'hi', 'ja', 'ko', 'zh', 'id']

mill = lambda lat: 1.25 * math.log(math.tan(math.pi / 4 + 0.4 * lat * math.pi / 180))
YTOP, YSPAN = mill(84.0), 2 * math.pi / (2400 / 1350)


def project(lon, lat):
    return round((lon + 180) / 360, 4), round((YTOP - mill(lat)) / YSPAN, 4)


# id, emoji, lat, lon, tz, continent, names (LANGS order), greeting, fact key
CITIES = [
    ('london', '💂', 51.51, -0.13, 'Europe/London', 'europe',
     ['Londra', 'London', 'London', 'Londres', 'Londres', 'Londra', 'Londres', 'Лондон', 'لندن', 'लंदन', 'ロンドン', '런던', '伦敦', 'London'],
     'Hello'),
    ('moscow', '🪆', 55.75, 37.62, 'Europe/Moscow', 'europe',
     ['Moskova', 'Moscow', 'Moskau', 'Moscú', 'Moscou', 'Mosca', 'Moscou', 'Москва', 'موسكو', 'मॉस्को', 'モスクワ', '모스크바', '莫斯科', 'Moskwa'],
     'Privet'),
    ('dubai', '🏙️', 25.20, 55.27, 'Asia/Dubai', 'asia',
     ['Dubai', 'Dubai', 'Dubai', 'Dubái', 'Dubaï', 'Dubai', 'Dubai', 'Дубай', 'دبي', 'दुबई', 'ドバイ', '두바이', '迪拜', 'Dubai'],
     'Marhaba'),
    ('agra', '🪷', 27.18, 78.04, 'Asia/Kolkata', 'asia',
     ['Agra', 'Agra', 'Agra', 'Agra', 'Agra', 'Agra', 'Agra', 'Агра', 'أغرا', 'आगरा', 'アーグラ', '아그라', '阿格拉', 'Agra'],
     'Namaste'),
    ('beijing', '🏮', 39.90, 116.40, 'Asia/Shanghai', 'asia',
     ['Pekin', 'Beijing', 'Peking', 'Pekín', 'Pékin', 'Pechino', 'Pequim', 'Пекин', 'بكين', 'बीजिंग', '北京', '베이징', '北京', 'Beijing'],
     'Nǐ hǎo'),
    ('cape_town', '🌊', -33.92, 18.42, 'Africa/Johannesburg', 'africa',
     ['Cape Town', 'Cape Town', 'Kapstadt', 'Ciudad del Cabo', 'Le Cap', 'Città del Capo', 'Cidade do Cabo', 'Кейптаун',
      'كيب تاون', 'केप टाउन', 'ケープタウン', '케이프타운', '开普敦', 'Cape Town'],
     'Howzit'),
    ('antarctica', '🐧', -63.40, -57.00, 'Antarctica/Palmer', 'antarctica',
     ['Antarktika', 'Antarctica', 'Antarktis', 'Antártida', 'Antarctique', 'Antartide', 'Antártida', 'Антарктида',
      'القارة القطبية الجنوبية', 'अंटार्कटिका', '南極', '남극', '南极洲', 'Antarktika'],
     'Brrr!'),
    ('machu_picchu', '🦙', -13.16, -72.55, 'America/Lima', 'southAmerica',
     ['Machu Picchu'] * 7 + ['Мачу-Пикчу', 'ماتشو بيتشو', 'माचू पिच्चू', 'マチュ・ピチュ', '마추픽추', '马丘比丘', 'Machu Picchu'],
     'Hola'),
    ('mexico', '🌮', 20.68, -88.57, 'America/Merida', 'northAmerica',
     ['Chichén Itzá'] * 7 + ['Чичен-Ица', 'تشيتشن إيتزا', 'चिचेन इत्ज़ा', 'チチェン・イッツァ', '치첸이트사', '奇琴伊察', 'Chichén Itzá'],
     '¡Hola!'),
    ('san_francisco', '🌉', 37.77, -122.42, 'America/Los_Angeles', 'northAmerica',
     ['San Francisco'] * 7 + ['Сан-Франциско', 'سان فرانسيسكو', 'सैन फ़्रांसिस्को', 'サンフランシスコ', '샌프란시스코', '旧金山', 'San Francisco'],
     'Hey there'),
]

FACTS = {
    'london': ['Big Ben aslında saat kulesinin içindeki büyük çanın adıdır.',
               'Big Ben is actually the name of the great bell inside the clock tower.',
               'Big Ben ist eigentlich der Name der großen Glocke im Uhrturm.',
               'Big Ben es en realidad el nombre de la gran campana de la torre del reloj.',
               "Big Ben est en fait le nom de la grande cloche de la tour de l'horloge.",
               "Big Ben è in realtà il nome della grande campana dentro la torre dell'orologio.",
               'Big Ben é na verdade o nome do grande sino dentro da torre do relógio.',
               'Биг-Бен — это на самом деле название большого колокола в часовой башне.',
               'بيغ بن هو في الحقيقة اسم الجرس الكبير داخل برج الساعة.',
               'बिग बेन असल में घंटाघर के अंदर लगी बड़ी घंटी का नाम है।',
               'ビッグ・ベンは、実は時計塔の中にある大きな鐘の名前です。',
               '빅벤은 사실 시계탑 안에 있는 큰 종의 이름이에요.',
               '大本钟其实是钟楼里那口大钟的名字。',
               'Big Ben sebenarnya adalah nama lonceng besar di dalam menara jam.'],
    'moscow': ["Aziz Vasil Katedrali'nin dokuz şapeli var ve her birinin kendi kubbesi bulunur.",
               "St Basil's Cathedral has nine chapels, each topped by its own dome.",
               'Die Basilius-Kathedrale hat neun Kapellen, jede mit eigener Kuppel.',
               'La catedral de San Basilio tiene nueve capillas, cada una con su propia cúpula.',
               'La cathédrale Saint-Basile compte neuf chapelles, chacune coiffée de son propre dôme.',
               'La cattedrale di San Basilio ha nove cappelle, ognuna con la sua cupola.',
               'A Catedral de São Basílio tem nove capelas, cada uma com sua própria cúpula.',
               'В храме Василия Блаженного девять церквей, и у каждой свой купол.',
               'لكاتدرائية القديس باسيل تسع كنائس صغيرة، لكل منها قبتها الخاصة.',
               'सेंट बेसिल कैथेड्रल में नौ चैपल हैं, हर एक पर अपना गुंबद है।',
               '聖ワシリイ大聖堂には9つの礼拝堂があり、それぞれに丸屋根があります。',
               '성 바실리 대성당에는 예배당이 아홉 개 있고 각각 돔이 얹혀 있어요.',
               '圣瓦西里大教堂有九座小教堂，每座都有自己的圆顶。',
               'Katedral Santo Basil punya sembilan kapel, masing-masing dengan kubahnya sendiri.'],
    'dubai': ["Burj Khalifa 828 metreyle dünyanın en yüksek binasıdır.",
              'The Burj Khalifa is the tallest building in the world, at 828 metres.',
              'Der Burj Khalifa ist mit 828 Metern das höchste Gebäude der Welt.',
              'El Burj Khalifa es el edificio más alto del mundo, con 828 metros.',
              'La Burj Khalifa est le plus haut bâtiment du monde, avec 828 mètres.',
              "Il Burj Khalifa è l'edificio più alto del mondo, con 828 metri.",
              'O Burj Khalifa é o prédio mais alto do mundo, com 828 metros.',
              'Бурдж-Халифа — самое высокое здание в мире: 828 метров.',
              'برج خليفة هو أطول مبنى في العالم بارتفاع 828 مترًا.',
              'बुर्ज ख़लीफ़ा 828 मीटर के साथ दुनिया की सबसे ऊँची इमारत है।',
              'ブルジュ・ハリファは高さ828メートルで、世界一高い建物です。',
              '부르즈 할리파는 828미터로 세계에서 가장 높은 건물이에요.',
              '哈利法塔高828米，是世界上最高的建筑。',
              'Burj Khalifa adalah gedung tertinggi di dunia, setinggi 828 meter.'],
    'agra': ["Tac Mahal'in beyaz mermeri sabahtan akşama renk değiştiriyormuş gibi görünür.",
             "The Taj Mahal's white marble seems to change colour from dawn to dusk.",
             'Der weiße Marmor des Taj Mahal scheint von morgens bis abends die Farbe zu wechseln.',
             'El mármol blanco del Taj Mahal parece cambiar de color del amanecer al anochecer.',
             "Le marbre blanc du Taj Mahal semble changer de couleur de l'aube au crépuscule.",
             "Il marmo bianco del Taj Mahal sembra cambiare colore dall'alba al tramonto.",
             'O mármore branco do Taj Mahal parece mudar de cor do amanhecer ao anoitecer.',
             'Белый мрамор Тадж-Махала будто меняет цвет от рассвета до заката.',
             'يبدو أن رخام تاج محل الأبيض يتغير لونه من الفجر حتى الغسق.',
             'ताज महल का सफ़ेद संगमरमर सुबह से शाम तक रंग बदलता हुआ लगता है।',
             'タージ・マハルの白い大理石は、夜明けから夕暮れまで色が変わって見えます。',
             '타지마할의 하얀 대리석은 새벽부터 해 질 녘까지 색이 바뀌는 것처럼 보여요.',
             '泰姬陵的白色大理石从黎明到黄昏仿佛会变换颜色。',
             'Marmer putih Taj Mahal seolah berubah warna dari fajar hingga senja.'],
    'beijing': ['Cennet Tapınağı tek bir çivi kullanılmadan inşa edilmiştir.',
                'The Temple of Heaven was built without a single nail.',
                'Der Himmelstempel wurde ohne einen einzigen Nagel gebaut.',
                'El Templo del Cielo se construyó sin un solo clavo.',
                'Le Temple du Ciel a été construit sans un seul clou.',
                'Il Tempio del Cielo è stato costruito senza un solo chiodo.',
                'O Templo do Céu foi construído sem um único prego.',
                'Храм Неба построен без единого гвоздя.',
                'بُني معبد السماء دون مسمار واحد.',
                'स्वर्ग का मंदिर एक भी कील के बिना बनाया गया था।',
                '天壇は釘を一本も使わずに建てられました。',
                '천단은 못을 하나도 쓰지 않고 지어졌어요.',
                '天坛的建造没有用一根钉子。',
                'Kuil Surga dibangun tanpa satu paku pun.'],
    'cape_town': ["Masa Dağı, Dünya'nın en yaşlı dağlarından biridir.",
                  'Table Mountain is one of the oldest mountains on Earth.',
                  'Der Tafelberg ist einer der ältesten Berge der Erde.',
                  'La Montaña de la Mesa es una de las montañas más antiguas de la Tierra.',
                  'La montagne de la Table est l’une des plus vieilles montagnes de la Terre.',
                  'La Table Mountain è una delle montagne più antiche della Terra.',
                  'A Montanha da Mesa é uma das montanhas mais antigas da Terra.',
                  'Столовая гора — одна из старейших гор на Земле.',
                  'جبل الطاولة هو من أقدم الجبال على وجه الأرض.',
                  'टेबल माउंटेन धरती के सबसे पुराने पहाड़ों में से एक है।',
                  'テーブルマウンテンは地球で最も古い山のひとつです。',
                  '테이블 마운틴은 지구에서 가장 오래된 산 중 하나예요.',
                  '桌山是地球上最古老的山脉之一。',
                  'Table Mountain adalah salah satu gunung tertua di Bumi.'],
    'antarctica': ["Antarktika, Dünya'daki tatlı suyun yaklaşık %70'ini barındırır.",
                   'Antarctica holds about 70% of all the fresh water on Earth.',
                   'In der Antarktis lagern etwa 70 % des Süßwassers der Erde.',
                   'La Antártida guarda cerca del 70 % del agua dulce de la Tierra.',
                   "L'Antarctique contient environ 70 % de l'eau douce de la Terre.",
                   "L'Antartide custodisce circa il 70% dell'acqua dolce della Terra.",
                   'A Antártida guarda cerca de 70% da água doce da Terra.',
                   'В Антарктиде хранится около 70 % пресной воды Земли.',
                   'تحتوي القارة القطبية الجنوبية على نحو 70٪ من المياه العذبة على الأرض.',
                   'धरती के लगभग 70% मीठे पानी अंटार्कटिका में है।',
                   '南極には地球の淡水の約70%があります。',
                   '남극에는 지구 담수의 약 70%가 있어요.',
                   '南极洲储存着地球上约70%的淡水。',
                   'Antarktika menyimpan sekitar 70% air tawar di Bumi.'],
    'machu_picchu': ['Machu Picchu, İnkalar tarafından harç kullanılmadan inşa edildi.',
                     'Machu Picchu was built by the Incas without using mortar.',
                     'Machu Picchu wurde von den Inka ganz ohne Mörtel erbaut.',
                     'Machu Picchu fue construido por los incas sin usar argamasa.',
                     'Machu Picchu a été bâti par les Incas sans mortier.',
                     'Machu Picchu fu costruita dagli Inca senza usare malta.',
                     'Machu Picchu foi construída pelos incas sem usar argamassa.',
                     'Мачу-Пикчу построили инки без всякого раствора.',
                     'بنى الإنكا ماتشو بيتشو دون استخدام الملاط.',
                     'माचू पिच्चू को इंका लोगों ने बिना गारे के बनाया था।',
                     'マチュ・ピチュはインカの人々がモルタルを使わずに築きました。',
                     '마추픽추는 잉카인들이 회반죽 없이 지었어요.',
                     '马丘比丘是印加人不用砂浆建成的。',
                     'Machu Picchu dibangun bangsa Inka tanpa menggunakan semen perekat.'],
    'mexico': ["Ekinokslarda Chichén Itzá'nın merdivenlerinden bir gölge yılan süzülür.",
               "At the equinox, a shadow serpent slides down Chichén Itzá's stairs.",
               'Zur Tagundnachtgleiche gleitet eine Schattenschlange die Treppe von Chichén Itzá hinab.',
               'En el equinoccio, una serpiente de sombra desciende por las escaleras de Chichén Itzá.',
               "À l'équinoxe, un serpent d'ombre glisse le long des marches de Chichén Itzá.",
               "All'equinozio, un serpente d'ombra scende lungo le scale di Chichén Itzá.",
               'No equinócio, uma serpente de sombra desce pelas escadas de Chichén Itzá.',
               'В дни равноденствия по лестнице Чичен-Ицы ползёт змея из тени.',
               'في الاعتدال، تنزلق أفعى من الظل على درجات تشيتشن إيتزا.',
               'विषुव के दिन चिचेन इत्ज़ा की सीढ़ियों पर छाया का एक साँप उतरता है।',
               '春分と秋分の日、チチェン・イッツァの階段を影の蛇が下ります。',
               '춘분과 추분에는 치첸이트사 계단을 따라 그림자 뱀이 내려와요.',
               '每逢春分秋分，奇琴伊察的台阶上会出现一条影子巨蛇。',
               'Saat ekuinoks, ular bayangan meluncur di tangga Chichén Itzá.'],
    'san_francisco': ["Golden Gate Köprüsü 'Uluslararası Turuncu' adlı bir renge boyanmıştır.",
                      'The Golden Gate Bridge is painted a colour called International Orange.',
                      'Die Golden Gate Bridge ist in einer Farbe namens „International Orange“ gestrichen.',
                      'El puente Golden Gate está pintado de un color llamado naranja internacional.',
                      'Le Golden Gate Bridge est peint d’une couleur appelée « orange international ».',
                      'Il Golden Gate Bridge è dipinto di un colore chiamato arancione internazionale.',
                      'A ponte Golden Gate é pintada com uma cor chamada laranja internacional.',
                      'Мост Золотые Ворота окрашен в цвет «международный оранжевый».',
                      'جسر البوابة الذهبية مطلي بلون يُسمى البرتقالي الدولي.',
                      'गोल्डन गेट ब्रिज को "इंटरनेशनल ऑरेंज" नाम के रंग से रंगा गया है।',
                      'ゴールデン・ゲート・ブリッジは「インターナショナル・オレンジ」という色で塗られています。',
                      '금문교는 "인터내셔널 오렌지"라는 색으로 칠해져 있어요.',
                      '金门大桥漆成了一种叫“国际橙”的颜色。',
                      'Jembatan Golden Gate dicat dengan warna bernama International Orange.'],
}

STAMP = (['Antarktika', 'Antarctica', 'Antarktis', 'Antártida', 'Antarctique', 'Antartide', 'Antártida', 'Антарктида',
          'القارة القطبية الجنوبية', 'अंटार्कटिका', '南極', '남극', '南极洲', 'Antarktika'],
         ["Antarktika'da çalış.", 'Study in Antarctica.', 'Lerne in der Antarktis.', 'Estudia en la Antártida.',
          'Étudie en Antarctique.', 'Studia in Antartide.', 'Estude na Antártida.', 'Позанимайся в Антарктиде.',
          'ادرس في القارة القطبية الجنوبية.', 'अंटार्कटिका में पढ़ाई करो।', '南極で勉強しよう。', '남극에서 공부해 보세요.',
          '在南极洲学习。', 'Belajarlah di Antarktika.'])

# Unlock order with (minutes, coins); existing cities keep their prices.
ORDER = [('istanbul', 0, 0), ('paris', 60, 50), ('london', 120, 100), ('rome', 180, 150), ('moscow', 270, 220),
         ('tokyo', 360, 300), ('beijing', 480, 400), ('cairo', 600, 500), ('dubai', 700, 580), ('agra', 800, 650),
         ('new_york', 900, 750), ('san_francisco', 1050, 850), ('mexico', 1200, 950), ('rio', 1500, 1200),
         ('machu_picchu', 1800, 1450), ('cape_town', 2100, 1650), ('sydney', 2400, 1800),
         ('antarctica', 3000, 2400)]


def camel(k):
    return ''.join(p.capitalize() for p in k.split('_'))


def main():
    p = os.path.join(ROOT, 'assets/catalog/catalog.json')
    cat = json.load(open(p), object_pairs_hook=collections.OrderedDict)
    tour = next(t for t in cat['themes'] if t['id'] == 'countries')
    by = {l['id'].split('.')[-1]: l for l in tour['levels']}
    template = by['paris']
    for (cid, emo, lat, lon, tz, cont, names, _) in CITIES:
        if cid in by:
            continue
        x, y = project(lon, lat)
        lv = collections.OrderedDict()
        lv['id'] = f'countries.{cid}'
        lv['order'] = 0
        lv['emoji'] = emo
        lv['name'] = collections.OrderedDict(zip(LANGS, names))
        lv['requiredMinutes'] = 0
        lv['coinPrice'] = 0
        lv['adUnlockable'] = template.get('adUnlockable', True)
        lv['sprite'] = cid
        lv['place'] = collections.OrderedDict(
            [('motion', 'pin'), ('x', x), ('y', y), ('size', 0.03), ('tz', tz), ('lat', lat), ('lon', lon),
             ('continent', cont)])
        by[cid] = lv
    levels = []
    for i, (cid, m, c) in enumerate(ORDER):
        lv = by[cid]
        lv['order'] = i
        lv['requiredMinutes'] = m
        lv['coinPrice'] = c
        levels.append(lv)
    tour['levels'] = levels
    json.dump(cat, open(p, 'w'), ensure_ascii=False, indent=2)
    open(p, 'a').write('\n')

    for li, lang in enumerate(LANGS):
        ap = os.path.join(ROOT, f'lib/l10n/app_{lang}.arb')
        arb = json.load(open(ap), object_pairs_hook=collections.OrderedDict)
        for (cid, *_rest) in CITIES:
            greet = _rest[-1]
            arb[f'greeting{camel(cid)}'] = greet
            arb[f'fact{camel(cid)}'] = FACTS[cid][li]
        arb['stampAntarctica'] = STAMP[0][li]
        arb['stampAntarcticaHow'] = STAMP[1][li]
        json.dump(arb, open(ap, 'w'), ensure_ascii=False, indent=2)
        open(ap, 'a').write('\n')
    print('ok', len(levels))


main()
