   # Ecoplat Konnect Payment Setup

   This app uses a hosted Konnect checkout flow. Do not put the Konnect secret API
   key in Flutter. The mobile app calls WordPress, and WordPress calls Konnect.

   ## Install the WordPress plugin

   1. Create this folder on WordPress:
      `wp-content/plugins/ecoplat-payment-api/`
   2. Copy `wordpress/ecoplat-payment-api.php` into that folder.
   3. Activate **Ecoplat Payment API** from the WordPress admin plugins page.

   ## Configure Konnect

   Add these constants to `wp-config.php`:

   ```php
   define('ECOPLAT_KONNECT_ENV', 'preprod'); // use 'prod' for live payments
   define('ECOPLAT_KONNECT_API_KEY', 'YOUR_KONNECT_API_KEY');
   define('ECOPLAT_KONNECT_RECEIVER_WALLET_ID', 'YOUR_RECEIVER_WALLET_ID');
   define('ECOPLAT_KONNECT_SUCCESS_URL', 'https://ecoplat.tn/payment-success/');
   define('ECOPLAT_KONNECT_FAIL_URL', 'https://ecoplat.tn/payment-failed/');
   ```

   Use `preprod` while testing. Switch to `prod` only when the production Konnect
   wallet and API key are ready.

   ## Mobile flow

   1. The app creates a WooCommerce order with `payment_method = konnect`.
   2. The app calls:
      `POST /wp-json/ecoplat/v1/payments/konnect/init`
   3. WordPress creates a Konnect payment session and returns `pay_url`.
   4. The app opens `pay_url` in the browser.
   5. After payment, the user taps **Verifier** in the app.
   6. The app calls:
      `GET /wp-json/ecoplat/v1/payments/konnect/status/{payment_ref}`
   7. If Konnect says the payment is paid, WordPress marks the order paid.

   ## Test checklist

   1. Keep `ECOPLAT_KONNECT_ENV` set to `preprod`.
   2. Create a customer order from the app and choose **Paiement en ligne**.
   3. Confirm the browser opens the Konnect checkout page.
   4. Complete the test payment.
   5. Return to the app and tap **Verifier**.
   6. Confirm the WooCommerce order changes from pending to paid/processing.
