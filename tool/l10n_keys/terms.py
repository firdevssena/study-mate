# Dev only: adds the name-filter and terms-of-use strings to every app_*.arb.
#   python3 tool/l10n_keys/terms.py
import json, pathlib, re

T = {
 'en': ('This name is not allowed. Please choose another.', 'Terms of use', 'By continuing you agree to the Terms of Use and Privacy Policy.'),
 'tr': ('Bu isme izin verilmiyor. Lütfen başka bir isim seç.', 'Kullanım koşulları', 'Devam ederek Kullanım Koşulları ve Gizlilik Politikası\'nı kabul etmiş olursun.'),
 'de': ('Dieser Name ist nicht erlaubt. Bitte wähle einen anderen.', 'Nutzungsbedingungen', 'Mit dem Fortfahren stimmst du den Nutzungsbedingungen und der Datenschutzerklärung zu.'),
 'es': ('Este nombre no está permitido. Elige otro.', 'Términos de uso', 'Al continuar aceptas los Términos de uso y la Política de privacidad.'),
 'fr': ('Ce nom n\'est pas autorisé. Choisis-en un autre.', 'Conditions d\'utilisation', 'En continuant, tu acceptes les Conditions d\'utilisation et la Politique de confidentialité.'),
 'it': ('Questo nome non è consentito. Scegline un altro.', 'Termini di utilizzo', 'Continuando accetti i Termini di utilizzo e l\'Informativa sulla privacy.'),
 'pt': ('Este nome não é permitido. Escolha outro.', 'Termos de uso', 'Ao continuar, você aceita os Termos de uso e a Política de privacidade.'),
 'nl': ('Deze naam is niet toegestaan. Kies een andere.', 'Gebruiksvoorwaarden', 'Door verder te gaan ga je akkoord met de Gebruiksvoorwaarden en het Privacybeleid.'),
 'sv': ('Det här namnet är inte tillåtet. Välj ett annat.', 'Användarvillkor', 'Genom att fortsätta godkänner du användarvillkoren och integritetspolicyn.'),
 'pl': ('Ta nazwa jest niedozwolona. Wybierz inną.', 'Warunki korzystania', 'Kontynuując, akceptujesz Warunki korzystania i Politykę prywatności.'),
 'ru': ('Это имя недопустимо. Выберите другое.', 'Условия использования', 'Продолжая, вы принимаете Условия использования и Политику конфиденциальности.'),
 'ar': ('هذا الاسم غير مسموح به. يرجى اختيار اسم آخر.', 'شروط الاستخدام', 'بالمتابعة فإنك توافق على شروط الاستخدام وسياسة الخصوصية.'),
 'hi': ('यह नाम अनुमत नहीं है। कृपया कोई और नाम चुनें।', 'उपयोग की शर्तें', 'जारी रखकर आप उपयोग की शर्तों और गोपनीयता नीति से सहमत होते हैं।'),
 'id': ('Nama ini tidak diizinkan. Silakan pilih yang lain.', 'Ketentuan penggunaan', 'Dengan melanjutkan, kamu menyetujui Ketentuan Penggunaan dan Kebijakan Privasi.'),
 'ja': ('この名前は使用できません。別の名前を選んでください。', '利用規約', '続行すると、利用規約とプライバシーポリシーに同意したことになります。'),
 'ko': ('이 이름은 사용할 수 없어요. 다른 이름을 골라 주세요.', '이용약관', '계속하면 이용약관 및 개인정보 처리방침에 동의하게 됩니다.'),
 'zh': ('此名称不可用，请换一个。', '使用条款', '继续即表示你同意使用条款和隐私政策。'),
}
KEYS = ('nameNotAllowed', 'termsOfUse', 'signInAgree')
root = pathlib.Path(__file__).resolve().parents[2] / 'lib' / 'l10n'
for lang, vals in T.items():
    f = root / f'app_{lang}.arb'
    text = f.read_text()
    if '"nameNotAllowed"' in text:
        continue
    lines = [f'  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}' for k, v in zip(KEYS, vals)]
    text = re.sub(r'\n}\s*$', ',\n' + ',\n'.join(lines) + '\n}\n', text.rstrip() + '\n')
    text = text.replace(',,\n', ',\n')
    json.loads(text)
    f.write_text(text)
    print('ok', lang)
