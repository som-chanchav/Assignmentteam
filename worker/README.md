# Bakong payments on Cloudflare Workers

The Worker named `assignmentteam` builds from the repository root using
`npx wrangler deploy`. It uses Firebase Auth and the existing Firestore database.
Firebase Cloud Functions and a Blaze upgrade are unnecessary for this path.

Before enabling payments, check the live Firestore rules. No client should be
able to read or write `bakongPayments` or `bakongReceipts`, change property
prices, or create or modify a confirmed online payment. Remove overlapping
wildcard permissions if necessary. Keep the existing pending cash booking
flow. The Worker uses Firestore IAM and is responsible for validating payments.

In Cloudflare, open the Worker and set these under Settings → Variables and Secrets.

| Name | Type | Value |
| --- | --- | --- |
| `FIREBASE_API_KEY` | Variable | Firebase client API key for `assignmentteam`, with Identity Toolkit access from the Worker |
| `FIREBASE_SERVICE_ACCOUNT` | Secret | JSON key for a dedicated Google Cloud service account in `assignmentteam` with `roles/datastore.user` |
| `BAKONG_TOKEN` | Secret | Fresh Bakong API token |
| `BAKONG_MERCHANT_NAME` | Variable | Name shown in the KHQR |
| `BAKONG_MERCHANT_CITY` | Variable | City shown in the KHQR |
| `BAKONG_API_HOST` | Variable | Optional. Use `sit-api-bakong.nbc.gov.kh` with matching SIT credentials for testing. Defaults to `api-bakong.nbc.gov.kh`. |

The Firebase project ID and Bakong receiving account are in `wrangler.jsonc`.
Keep both secret values out of GitHub and Flutter. Set `BAKONG_PAYMENTS_ENABLED`
to `true` only after the Firestore rules and credentials are ready. After deploying the Worker,
start Flutter with its public URL:

```powershell
flutter run --dart-define=BAKONG_WORKER_URL=https://assignmentteam.YOUR-SUBDOMAIN.workers.dev
```

The QR dialog checks payment while open. The Worker locks each successful
Bakong transaction to one confirmed Firestore booking in an atomic commit.
Test successful, pending, and expired payments using SIT before switching to
production credentials.
