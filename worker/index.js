import { BakongKHQR, IndividualInfo, khqrData } from 'bakong-khqr';

const authEndpoint = 'https://oauth2.googleapis.com/token';
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers':
    'authorization, content-type, x-firebase-appcheck, firebase-instance-id-token, x-firebase-client',
};
let cachedAccessToken;

class PaymentError extends Error {
  constructor(httpStatus, status, message) {
    super(message);
    this.httpStatus = httpStatus;
    this.status = status;
  }
}

async function request(url, options) {
  return fetch(url, { ...options, redirect: 'error', signal: AbortSignal.timeout(10000) });
}

async function authenticate(req, env) {
  const idToken = req.headers.get('Authorization')?.match(/^Bearer (\S+)$/i)?.[1];
  if (!idToken) throw new PaymentError(401, 'UNAUTHENTICATED', 'Sign in first.');
  if (!env.FIREBASE_API_KEY) throw new Error('Firebase client API key is missing.');
  const url = new URL('https://identitytoolkit.googleapis.com/v1/accounts:lookup');
  url.searchParams.set('key', env.FIREBASE_API_KEY);
  const response = await request(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ idToken }),
  });
  const uid = response.ok ? (await response.json()).users?.[0]?.localId : null;
  if (!uid) throw new PaymentError(401, 'UNAUTHENTICATED', 'Invalid Firebase session.');
  return uid;
}

function base64url(bytes) {
  return btoa(String.fromCharCode(...bytes)).replaceAll('+', '-')
    .replaceAll('/', '_').replace(/=+$/, '');
}

async function firestoreToken(env) {
  if (cachedAccessToken?.expiresAt > Date.now()) return cachedAccessToken.value;
  const credentials = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT);
  if (credentials.project_id !== env.FIREBASE_PROJECT_ID) {
    throw new Error('Service account belongs to a different Firebase project.');
  }
  const encode = (value) => base64url(new TextEncoder().encode(JSON.stringify(value)));
  const now = Math.floor(Date.now() / 1000);
  const assertion = encode({ alg: 'RS256', typ: 'JWT' }) + '.' + encode({
    iss: credentials.client_email,
    scope: 'https://www.googleapis.com/auth/datastore',
    aud: authEndpoint,
    iat: now,
    exp: now + 3600,
  });
  const keyBytes = Uint8Array.from(atob(credentials.private_key
    .replace(/-----[^-]+-----|\s/g, '')), (char) => char.charCodeAt(0));
  const algorithm = { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' };
  const key = await crypto.subtle.importKey('pkcs8', keyBytes, algorithm, false, ['sign']);
  const signature = await crypto.subtle.sign(algorithm, key, new TextEncoder().encode(assertion));
  const response = await request(authEndpoint, {
    method: 'POST',
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: assertion + '.' + base64url(new Uint8Array(signature)),
    }),
  });
  if (!response.ok) throw new Error('Firestore authorization failed.');
  const result = await response.json();
  cachedAccessToken = {
    value: result.access_token, expiresAt: Date.now() + (result.expires_in - 60) * 1000,
  };
  return cachedAccessToken.value;
}

function fields(data) {
  return Object.fromEntries(Object.entries(data).map(([key, value]) => {
    if (value instanceof Date) return [key, { timestampValue: value.toISOString() }];
    if (typeof value === 'string') return [key, { stringValue: value }];
    if (Number.isSafeInteger(value)) return [key, { integerValue: String(value) }];
    if (typeof value === 'number') return [key, { doubleValue: value }];
    return [key, { mapValue: { fields: fields(value) } }];
  }));
}

function firestore(env) {
  const prefix = 'projects/' + env.FIREBASE_PROJECT_ID + '/databases/(default)/documents';
  async function call(path, body) {
    return request('https://firestore.googleapis.com/v1/' + prefix + path, {
      method: body ? 'POST' : 'GET',
      headers: {
        Authorization: 'Bearer ' + await firestoreToken(env),
        'Content-Type': 'application/json',
      },
      body: body && JSON.stringify(body),
    });
  }
  return {
    async get(path) {
      const response = await call('/' + path);
      if (response.status === 404) return null;
      if (!response.ok) throw new Error('Firestore document lookup failed.');
      return response.json();
    },
    commit: (writes) => call(':commit', { writes }),
    create: (path, data) => ({
      update: { name: prefix + '/' + path, fields: fields(data) },
      currentDocument: { exists: false },
    }),
  };
}

async function createPayment(data, uid, env) {
  const { hotelId, duration, guestsCount, checkInMs, customerName, customerPhone, note } = data;
  if (typeof hotelId !== 'string' || !hotelId || hotelId.includes('/') ||
      ![1, 2, 3, 6, 12].includes(duration) ||
      !Number.isInteger(guestsCount) || guestsCount < 1 || guestsCount > 100 ||
      !Number.isInteger(checkInMs) || Math.abs(checkInMs - Date.now()) > 367 * 86400000 ||
      ![customerName, customerPhone, note].every((value) =>
        typeof value === 'string' && value.length <= 500)) {
    throw new PaymentError(400, 'INVALID_ARGUMENT', 'Invalid booking details.');
  }
  const db = firestore(env);
  const hotel = (await db.get('hotels/' + encodeURIComponent(hotelId)))?.fields;
  const price = Number(hotel?.price?.integerValue ?? hotel?.price?.doubleValue);
  const cents = Math.round(price * duration * 100);
  if (!Number.isSafeInteger(cents) || cents <= 0 ||
      !env.BAKONG_ACCOUNT_ID || !env.BAKONG_MERCHANT_NAME || !env.BAKONG_MERCHANT_CITY) {
    throw new PaymentError(400, 'FAILED_PRECONDITION', 'Missing price or merchant configuration.');
  }
  const id = crypto.randomUUID().replaceAll('-', '');
  const expiresAt = Date.now() + 300000;
  const qr = new BakongKHQR().generateIndividual(new IndividualInfo(
    env.BAKONG_ACCOUNT_ID, env.BAKONG_MERCHANT_NAME, env.BAKONG_MERCHANT_CITY, {
      currency: khqrData.currency.usd,
      amount: cents / 100,
      billNumber: id.slice(0, 20),
      expirationTimestamp: expiresAt,
    },
  ));
  if (!qr.data?.qr || !qr.data?.md5) {
    throw new PaymentError(400, 'FAILED_PRECONDITION', 'Could not generate the KHQR.');
  }
  const booking = {
    hotelId, duration, guestsCount, customerName, customerPhone, note,
    hotelName: hotel.name?.stringValue ?? hotel.title?.stringValue ?? '',
    hotelLocation: hotel.location?.stringValue ?? '',
    hotelImage: hotel.imageUrl?.stringValue ?? '',
    hotelPrice: price, totalPrice: cents / 100,
    checkInDate: new Date(checkInMs), createdAt: new Date(),
    userId: uid, status: 'confirmed', paymentType: 'pay_online', paymentMethod: 'bakong_khqr',
  };
  const saved = await db.commit([db.create('bakongPayments/' + id, {
    uid, account: env.BAKONG_ACCOUNT_ID, cents, expiresAt, md5: qr.data.md5,
    state: 'pending', booking,
  })]);
  if (!saved.ok) throw new Error('Failed to save the payment reference.');
  return { id, amount: cents / 100, expiresAt, qr: qr.data.qr };
}

async function checkPayment({ id }, uid, env) {
  if (typeof id !== 'string' || !/^[a-f0-9]{32}$/.test(id)) {
    throw new PaymentError(400, 'INVALID_ARGUMENT', 'Invalid payment reference.');
  }
  const db = firestore(env);
  const path = 'bakongPayments/' + id;
  const document = await db.get(path);
  const intent = document?.fields;
  if (intent?.uid?.stringValue !== uid) {
    throw new PaymentError(404, 'NOT_FOUND', 'Payment not found.');
  }
  if (intent.state.stringValue === 'paid') return { state: 'paid' };
  const host = env.BAKONG_API_HOST ?? 'api-bakong.nbc.gov.kh';
  if (!['api-bakong.nbc.gov.kh', 'sit-api-bakong.nbc.gov.kh'].includes(host) ||
      !env.BAKONG_TOKEN) throw new Error('Bakong is not configured.');
  const response = await request('https://' + host + '/v1/check_transaction_by_md5', {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + env.BAKONG_TOKEN, 'Content-Type': 'application/json' },
    body: JSON.stringify({ md5: intent.md5.stringValue }),
  });
  const result = await response.json();
  if (result.responseCode === 1 && result.errorCode === 1 && [200, 404].includes(response.status)) {
    return { state: Date.now() >= Number(intent.expiresAt.integerValue) ? 'expired' : 'pending' };
  }
  if (!response.ok || result.responseCode !== 0) {
    throw new PaymentError(503, 'UNAVAILABLE', 'Bakong could not verify payment.');
  }
  const payment = result.data;
  if (payment?.toAccountId !== intent.account.stringValue || payment.currency !== 'USD' ||
      Number(payment.amount) !== Number(intent.cents.integerValue) / 100 ||
      !/^[a-fA-F0-9]{64}$/.test(payment.hash ?? '')) {
    throw new PaymentError(400, 'FAILED_PRECONDITION', 'Payment details do not match.');
  }
  const booking = db.create('bookings/' + id, {});
  booking.update.fields = intent.booking.mapValue.fields;
  const saved = await db.commit([
    db.create('bakongReceipts/' + payment.hash.toLowerCase(), { paymentId: id }),
    booking,
    {
      update: { name: document.name, fields: fields({ state: 'paid' }) },
      updateMask: { fieldPaths: ['state'] },
      currentDocument: { updateTime: document.updateTime },
    },
  ]);
  if (!saved.ok && (await db.get(path))?.fields?.state?.stringValue !== 'paid') {
    throw new PaymentError(409, 'ABORTED', 'Payment confirmation could not be saved.');
  }
  return { state: 'paid' };
}

export default {
  async fetch(req, env) {
    const path = new URL(req.url).pathname;
    if (path === '/' && req.method === 'GET') return new Response('Bakong payment worker');
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
    try {
      if (req.method !== 'POST' || !['/createBakongPayment', '/checkBakongPayment'].includes(path)) {
        throw new PaymentError(404, 'NOT_FOUND', 'Unknown payment endpoint.');
      }
      if (env.BAKONG_PAYMENTS_ENABLED !== 'true') {
        throw new PaymentError(503, 'UNAVAILABLE', 'Bakong payments are not enabled.');
      }
      const uid = await authenticate(req, env);
      const input = await req.json().catch(() => null);
      if (!input?.data || typeof input.data !== 'object') {
        throw new PaymentError(400, 'INVALID_ARGUMENT', 'Invalid payment request.');
      }
      const data = path === '/createBakongPayment'
        ? await createPayment(input.data, uid, env)
        : await checkPayment(input.data, uid, env);
      return Response.json({ result: data }, { headers: cors });
    } catch (error) {
      const expected = error instanceof PaymentError;
      return Response.json({
        error: {
          status: expected ? error.status : 'INTERNAL',
          message: expected ? error.message : 'Payment service unavailable.',
        },
      }, { status: expected ? error.httpStatus : 500, headers: cors });
    }
  },
};
