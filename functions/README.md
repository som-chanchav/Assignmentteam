# Bakong KHQR setup

The Flutter app calls `createBakongPayment` and `checkBakongPayment` in the default Firebase Functions region, `us-central1`. The booking is created only after the server verifies the dynamic KHQR payment. The dialog polls while open.

Before deploying to the Firebase project used by Flutter:

1. Set `BAKONG_ACCOUNT_ID`, `BAKONG_MERCHANT_NAME`, `BAKONG_MERCHANT_CITY` and, if needed, `BAKONG_BASE_URL` in `functions/.env.<project-id>`. Keep the token out of every dotenv file used by Flutter. Run `firebase functions:secrets:set BAKONG_TOKEN --project <project-id>` and enter a fresh token at its prompt.
2. Check the deployed Firestore rules. Clients must have no access to `bakongPayments` or `bakongReceipts`, including through wildcard rules. Only trusted staff should be able to change hotel prices. Keep the existing cash booking create flow but allow client creation only for pending cash bookings. Client cancellation must not be able to change payment fields or mark anything confirmed. The Admin SDK in Functions writes confirmed bookings.
3. Use a Firebase project with Cloud Functions enabled. Run `npm ci --prefix functions`, then `firebase deploy --only functions --project <project-id>`. Verify with the official SIT API and a matching test account and token before enabling production payments.
