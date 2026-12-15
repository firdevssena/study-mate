// Sends a push when a friend's poke, coffee, line or emoji lands in an inbox.
const {onDocumentCreated} = require('firebase-functions/v2/firestore');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore} = require('firebase-admin/firestore');
const {getMessaging} = require('firebase-admin/messaging');

initializeApp();

const TEXT = {
  tr: {poke: '👉 seni dürttü', coffee: '☕ sana kahve ısmarladı', line: 'sana bir mesaj gönderdi', emoji: ''},
  en: {poke: '👉 poked you', coffee: '☕ bought you a coffee', line: 'sent you a message', emoji: ''},
  de: {poke: '👉 hat dich angestupst', coffee: '☕ hat dir einen Kaffee spendiert', line: 'hat dir eine Nachricht geschickt', emoji: ''},
  es: {poke: '👉 te dio un toque', coffee: '☕ te invitó a un café', line: 'te envió un mensaje', emoji: ''},
  fr: {poke: '👉 t\'a fait un coucou', coffee: '☕ t\'a offert un café', line: 't\'a envoyé un message', emoji: ''},
};

exports.notifySignal = onDocumentCreated('users/{uid}/inbox/{id}', async (event) => {
  const s = event.data?.data();
  if (!s) return;
  const db = getFirestore();
  const [push, from] = await Promise.all([
    db.doc(`users/${event.params.uid}/private/push`).get(),
    db.doc(`users/${s.from}`).get(),
  ]);
  const token = push.get('token');
  if (!token) return;
  const t = TEXT[push.get('lang')] ?? TEXT.en;
  const name = from.get('nickname') ?? 'Focus: Study Mate';
  const body = s.kind === 'emoji' ? s.emoji : (t[s.kind] ?? t.poke);
  try {
    await getMessaging().send({
      token,
      notification: {title: name, body},
      apns: {payload: {aps: {sound: 'default'}}},
    });
  } catch (e) {
    // A stale token: forget it so we stop trying.
    if (e.code === 'messaging/registration-token-not-registered') await push.ref.delete();
  }
});
