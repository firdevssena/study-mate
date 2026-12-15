# Dev only: adds the coin-video strings to every app_*.arb.
#   python3 tool/l10n_keys/coin_ad.py
import json, pathlib, re

T = {
 'en': ('Free coins', 'Watch a short video and get {coins} coins. You can do this once every 3 hours.', 'Watch video', '+{coins} coins!'),
 'tr': ('Bedava coin', 'Kısa bir video izle, {coins} coin kazan. Bunu 3 saatte bir yapabilirsin.', 'Video izle', '+{coins} coin!'),
 'de': ('Gratis-Münzen', 'Sieh dir ein kurzes Video an und erhalte {coins} Münzen. Das geht alle 3 Stunden einmal.', 'Video ansehen', '+{coins} Münzen!'),
 'es': ('Monedas gratis', 'Mira un vídeo corto y consigue {coins} monedas. Puedes hacerlo una vez cada 3 horas.', 'Ver vídeo', '¡+{coins} monedas!'),
 'fr': ('Pièces gratuites', 'Regarde une courte vidéo et gagne {coins} pièces. Possible une fois toutes les 3 heures.', 'Regarder', '+{coins} pièces !'),
 'it': ('Monete gratis', 'Guarda un breve video e ottieni {coins} monete. Puoi farlo una volta ogni 3 ore.', 'Guarda video', '+{coins} monete!'),
 'pt': ('Moedas grátis', 'Assista a um vídeo curto e ganhe {coins} moedas. Dá para fazer uma vez a cada 3 horas.', 'Ver vídeo', '+{coins} moedas!'),
 'nl': ('Gratis munten', 'Bekijk een korte video en krijg {coins} munten. Dit kan eens per 3 uur.', 'Video bekijken', '+{coins} munten!'),
 'sv': ('Gratis mynt', 'Titta på en kort video och få {coins} mynt. Det går en gång var tredje timme.', 'Titta på video', '+{coins} mynt!'),
 'pl': ('Darmowe monety', 'Obejrzyj krótki film i zdobądź {coins} monet. Możesz to robić raz na 3 godziny.', 'Obejrzyj film', '+{coins} monet!'),
 'ru': ('Бесплатные монеты', 'Посмотри короткое видео и получи {coins} монет. Можно раз в 3 часа.', 'Смотреть видео', '+{coins} монет!'),
 'ar': ('عملات مجانية', 'شاهد فيديو قصيرًا واحصل على {coins} عملة. يمكنك ذلك مرة كل 3 ساعات.', 'شاهد الفيديو', '+{coins} عملة!'),
 'hi': ('मुफ़्त सिक्के', 'एक छोटा वीडियो देखें और {coins} सिक्के पाएं। यह हर 3 घंटे में एक बार कर सकते हैं।', 'वीडियो देखें', '+{coins} सिक्के!'),
 'id': ('Koin gratis', 'Tonton video singkat dan dapatkan {coins} koin. Bisa sekali setiap 3 jam.', 'Tonton video', '+{coins} koin!'),
 'ja': ('無料コイン', '短い動画を見て{coins}コインをゲット。3時間に1回できます。', '動画を見る', '+{coins}コイン！'),
 'ko': ('무료 코인', '짧은 영상을 보고 코인 {coins}개를 받으세요. 3시간마다 한 번 가능해요.', '영상 보기', '+{coins} 코인!'),
 'zh': ('免费金币', '观看一段短视频即可获得 {coins} 枚金币。每 3 小时可领取一次。', '观看视频', '+{coins} 金币！'),
}
KEYS = ('coinAdTitle', 'coinAdBody', 'coinAdWatch', 'coinAdDone')
root = pathlib.Path(__file__).resolve().parents[2] / 'lib' / 'l10n'
for lang, vals in T.items():
    f = root / f'app_{lang}.arb'
    text = f.read_text()
    if '"coinAdTitle"' in text:
        continue
    lines = []
    for k, v in zip(KEYS, vals):
        lines.append(f'  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}')
        if lang == 'en' and '{coins}' in v:
            lines.append(f'  "@{k}": {{"placeholders": {{"coins": {{"type": "int"}}}}}}')
    text = re.sub(r'\n}\s*$', ',\n' + ',\n'.join(lines) + '\n}\n', text.rstrip() + '\n')
    text = text.replace(',,\n', ',\n')
    json.loads(text)
    f.write_text(text)
    print('ok', lang)
