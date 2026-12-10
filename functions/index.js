const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const { BakongKHQR, IndividualInfo, khqrData } = require('bakong-khqr');
const QRCode = require('qrcode');

initializeApp();
const db = getFirestore();
const token = defineSecret('BAKONG_TOKEN');
const intents = db.collection('bakongPayments');

function userId(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  return request.auth.uid;
}

exports.createBakongPayment = onCall(async (request) => {
  const uid = userId(request);
  const { hotelId, duration, guestsCount, checkInMs, customerName,
    customerPhone, note } = request.data ?? {};
  if (typeof hotelId !== 'string' || !hotelId || hotelId.includes('/') ||
      ![1, 2, 3, 6, 12].includes(duration) ||
      !Number.isInteger(guestsCount) || guestsCount < 1 ||
      !Number.isInteger(checkInMs) || Math.abs(checkInMs - Date.now()) > 367 * 86400000 ||
      ![customerName, customerPhone, note].every((value) =>
        typeof value === 'string' && value.length <= 500)) {
    throw new HttpsError('invalid-argument', 'Invalid booking details.');
  }
  const hotel = (await db.collection('hotels').doc(hotelId).get()).data();
  const cents = Math.round(hotel?.price * duration * 100);
  if (!Number.isSafeInteger(cents) || cents <= 0) {
    throw new HttpsError('failed-precondition', 'No valid property price.');
  }
  const account = process.env.BAKONG_ACCOUNT_ID;
  const name = process.env.BAKONG_MERCHANT_NAME;
  const city = process.env.BAKONG_MERCHANT_CITY;
  if (!account || !name || !city) {
    throw new HttpsError('failed-precondition', 'Bakong merchant is not configured.');
  }
  const ref = intents.doc();
  const expiresAt = Date.now() + 5 * 60000;
  const amount = cents / 100;
  const qr = new BakongKHQR().generateIndividual(new IndividualInfo(account, name, city, {
    currency: khqrData.currency.usd,
    amount,
    billNumber: ref.id,
    expirationTimestamp: expiresAt,
  }));
  if (!qr.data?.qr || !qr.data?.md5) {
    throw new HttpsError('failed-precondition', 'Could not generate a valid KHQR.');
  }
  const png = await QRCode.toBuffer(qr.data.qr, { width: 420 });
  await ref.create({
    uid, account, cents, expiresAt, md5: qr.data.md5, state: 'pending',
    booking: {
      hotelId, duration, guestsCount, customerName, customerPhone, note,
      hotelName: hotel.name ?? hotel.title ?? '',
      hotelLocation: hotel.location ?? '',
      hotelImage: hotel.imageUrl ?? '',
      hotelPrice: hotel.price,
      totalPrice: amount,
      checkInDate: Timestamp.fromMillis(checkInMs),
      createdAt: Timestamp.now(),
      paymentType: 'pay_online', paymentMethod: 'bakong_khqr',
    },
  });
  return { id: ref.id, amount, expiresAt, image: png.toString('base64') };
});

exports.checkBakongPayment = onCall({ secrets: [token] }, async (request) => {
  const uid = userId(request);
  const id = request.data?.id;
  if (typeof id !== 'string' || !/^[a-zA-Z0-9]{20}$/.test(id)) {
    throw new HttpsError('invalid-argument', 'Invalid payment reference.');
  }
  const ref = intents.doc(id);
  const intent = (await ref.get()).data();
  if (!intent || intent.uid !== uid) {
    throw new HttpsError('not-found', 'Payment not found.');
  }
  if (intent.state === 'paid') return { state: 'paid' };

  const base = process.env.BAKONG_BASE_URL ?? 'https://api-bakong.nbc.gov.kh';
  const url = new URL('/v1/check_transaction_by_md5', base);
  if (url.protocol !== 'https:' ||
      !['api-bakong.nbc.gov.kh', 'sit-api-bakong.nbc.gov.kh'].includes(url.hostname)) {
    throw new HttpsError('failed-precondition', 'Invalid Bakong API host.');
  }
  const response = await fetch(url, {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + token.value(), 'Content-Type': 'application/json' },
    body: JSON.stringify({ md5: intent.md5 }),
    redirect: 'error',
    signal: AbortSignal.timeout(10000),
  });
  const result = await response.json();
  if (result.responseCode === 1 && result.errorCode === 1 && [200, 404].includes(response.status)) {
    return { state: Date.now() >= intent.expiresAt ? 'expired' : 'pending' };
  }
  if (!response.ok || result.responseCode !== 0) {
    throw new HttpsError('unavailable', 'Bakong could not verify payment.');
  }
  const payment = result.data;
  if (payment?.toAccountId !== intent.account || payment.currency !== 'USD' ||
      Number(payment.amount) !== intent.cents / 100 ||
      !/^[a-fA-F0-9]{64}$/.test(payment.hash ?? '')) {
    throw new HttpsError('failed-precondition', 'Payment details do not match.');
  }
  const receipt = db.collection('bakongReceipts').doc(payment.hash.toLowerCase());
  await db.runTransaction(async (transaction) => {
    const current = (await transaction.get(ref)).data();
    if (current.state === 'paid') return;
    if ((await transaction.get(receipt)).exists) {
      throw new HttpsError('already-exists', 'Payment already used.');
    }
    transaction.create(receipt, { paymentId: id });
    transaction.create(db.collection('bookings').doc(id), {
      ...intent.booking, userId: uid, status: 'confirmed',
    });
    transaction.update(ref, { state: 'paid' });
  });
  return { state: 'paid' };
});
