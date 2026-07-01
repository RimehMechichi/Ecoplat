<?php
/**
 * Plugin Name: Ecoplat Payment API
 * Description: Mobile payment endpoints for Ecoplat Konnect checkout.
 * Version: 1.0.0
 */

if (!defined('ABSPATH')) {
    exit;
}

add_action('rest_api_init', function () {
    register_rest_route('ecoplat/v1', '/payments/konnect/init', array(
        'methods' => 'POST',
        'callback' => 'ecoplat_konnect_init_payment',
        'permission_callback' => 'ecoplat_payment_require_user',
    ));

    register_rest_route('ecoplat/v1', '/payments/konnect/status/(?P<payment_ref>[A-Za-z0-9_-]+)', array(
        'methods' => 'GET',
        'callback' => 'ecoplat_konnect_payment_status',
        'permission_callback' => 'ecoplat_payment_require_user',
        'args' => array(
            'payment_ref' => array(
                'required' => true,
                'sanitize_callback' => 'sanitize_text_field',
            ),
        ),
    ));

    register_rest_route('ecoplat/v1', '/payments/konnect/webhook', array(
        'methods' => array('GET', 'POST'),
        'callback' => 'ecoplat_konnect_webhook',
        'permission_callback' => '__return_true',
    ));
});

function ecoplat_payment_require_user() {
    return get_current_user_id() > 0 || current_user_can('manage_woocommerce');
}

function ecoplat_konnect_api_base() {
    $env = defined('ECOPLAT_KONNECT_ENV') ? ECOPLAT_KONNECT_ENV : 'preprod';
    return $env === 'prod'
        ? 'https://api.konnect.network/api/v2'
        : 'https://api.preprod.konnect.network/api/v2';
}

function ecoplat_konnect_api_key() {
    return defined('ECOPLAT_KONNECT_API_KEY') ? ECOPLAT_KONNECT_API_KEY : '';
}

function ecoplat_konnect_wallet_id() {
    return defined('ECOPLAT_KONNECT_RECEIVER_WALLET_ID')
        ? ECOPLAT_KONNECT_RECEIVER_WALLET_ID
        : '';
}

function ecoplat_konnect_return_url($constant, $fallback_path) {
    if (defined($constant) && constant($constant)) {
        return constant($constant);
    }

    return home_url($fallback_path);
}

function ecoplat_konnect_init_payment(WP_REST_Request $request) {
    if (!function_exists('wc_get_order')) {
        return new WP_Error('woocommerce_missing', 'WooCommerce is required.', array('status' => 500));
    }

    $api_key = ecoplat_konnect_api_key();
    $wallet_id = ecoplat_konnect_wallet_id();

    if (!$api_key || !$wallet_id) {
        return new WP_Error(
            'konnect_not_configured',
            'Konnect API key or receiver wallet id is missing.',
            array('status' => 500)
        );
    }

    $order_id = absint($request->get_param('order_id'));
    $order = wc_get_order($order_id);

    if (!$order) {
        return new WP_Error('order_not_found', 'Order not found.', array('status' => 404));
    }

    $current_user_id = get_current_user_id();
    if (!current_user_can('manage_woocommerce') && (int) $order->get_customer_id() !== $current_user_id) {
        return new WP_Error('forbidden_order', 'You cannot pay this order.', array('status' => 403));
    }

    $amount = (int) round(((float) $order->get_total()) * 1000);
    if ($amount <= 0) {
        return new WP_Error('invalid_amount', 'Order amount must be greater than zero.', array('status' => 400));
    }

    $billing_first_name = $order->get_billing_first_name();
    $billing_last_name = $order->get_billing_last_name();

    $body = array(
        'receiverWalletId' => $wallet_id,
        'token' => $order->get_currency() ?: 'TND',
        'amount' => $amount,
        'type' => 'immediate',
        'description' => sprintf('Commande #%d', $order_id),
        'acceptedPaymentMethods' => array('wallet', 'bank_card', 'e-DINAR'),
        'lifespan' => 10,
        'checkoutForm' => true,
        'addPaymentFeesToAmount' => false,
        'firstName' => $billing_first_name ?: 'Client',
        'lastName' => $billing_last_name ?: 'Ecoplat',
        'phoneNumber' => $order->get_billing_phone(),
        'email' => $order->get_billing_email(),
        'orderId' => (string) $order_id,
        'webhook' => rest_url('ecoplat/v1/payments/konnect/webhook'),
        'successUrl' => ecoplat_konnect_return_url('ECOPLAT_KONNECT_SUCCESS_URL', '/payment-success/'),
        'failUrl' => ecoplat_konnect_return_url('ECOPLAT_KONNECT_FAIL_URL', '/payment-failed/'),
        'theme' => 'light',
    );

    $response = wp_remote_post(ecoplat_konnect_api_base() . '/payments/init-payment', array(
        'timeout' => 30,
        'headers' => array(
            'Content-Type' => 'application/json',
            'x-api-key' => $api_key,
        ),
        'body' => wp_json_encode($body),
    ));

    if (is_wp_error($response)) {
        return new WP_Error('konnect_request_failed', $response->get_error_message(), array('status' => 502));
    }

    $status_code = wp_remote_retrieve_response_code($response);
    $data = json_decode(wp_remote_retrieve_body($response), true);

    if ($status_code < 200 || $status_code >= 300 || !is_array($data)) {
        return new WP_Error(
            'konnect_init_failed',
            'Konnect payment creation failed.',
            array('status' => 502, 'response' => $data)
        );
    }

    $payment_ref = isset($data['paymentRef']) ? sanitize_text_field($data['paymentRef']) : '';
    $pay_url = isset($data['payUrl']) ? esc_url_raw($data['payUrl']) : '';

    if (!$payment_ref || !$pay_url) {
        return new WP_Error('konnect_invalid_response', 'Konnect response is missing paymentRef or payUrl.', array('status' => 502));
    }

    $order->update_meta_data('_ecoplat_konnect_payment_ref', $payment_ref);
    $order->update_meta_data('_ecoplat_konnect_pay_url', $pay_url);
    $order->save();

    return rest_ensure_response(array(
        'payment_ref' => $payment_ref,
        'pay_url' => $pay_url,
        'order_id' => $order_id,
    ));
}

function ecoplat_konnect_payment_status(WP_REST_Request $request) {
    $payment_ref = sanitize_text_field($request->get_param('payment_ref'));
    return ecoplat_konnect_sync_payment($payment_ref);
}

function ecoplat_konnect_webhook(WP_REST_Request $request) {
    $payment_ref = sanitize_text_field(
        $request->get_param('payment_ref')
            ?: $request->get_param('paymentRef')
            ?: $request->get_param('payment_ref_id')
    );

    if (!$payment_ref) {
        $json = $request->get_json_params();
        if (is_array($json)) {
            $payment_ref = sanitize_text_field(
                $json['payment_ref'] ?? $json['paymentRef'] ?? $json['payment_ref_id'] ?? ''
            );
        }
    }

    if (!$payment_ref) {
        return new WP_Error('missing_payment_ref', 'Missing payment reference.', array('status' => 400));
    }

    return ecoplat_konnect_sync_payment($payment_ref);
}

function ecoplat_konnect_sync_payment($payment_ref) {
    $api_key = ecoplat_konnect_api_key();

    if (!$api_key) {
        return new WP_Error('konnect_not_configured', 'Konnect API key is missing.', array('status' => 500));
    }

    $response = wp_remote_get(ecoplat_konnect_api_base() . '/payments/' . rawurlencode($payment_ref), array(
        'timeout' => 30,
        'headers' => array('x-api-key' => $api_key),
    ));

    if (is_wp_error($response)) {
        return new WP_Error('konnect_status_failed', $response->get_error_message(), array('status' => 502));
    }

    $status_code = wp_remote_retrieve_response_code($response);
    $data = json_decode(wp_remote_retrieve_body($response), true);

    if ($status_code < 200 || $status_code >= 300 || !is_array($data)) {
        return new WP_Error('konnect_status_failed', 'Unable to get Konnect payment status.', array('status' => 502));
    }

    $payment_data = isset($data['payment']) && is_array($data['payment']) ? $data['payment'] : $data;
    $payment_status = strtolower((string) (
        $payment_data['status']
            ?? $payment_data['paymentStatus']
            ?? $payment_data['state']
            ?? ''
    ));

    $paid = in_array($payment_status, array('paid', 'completed', 'success', 'done'), true);
    $order = ecoplat_konnect_find_order_by_payment_ref($payment_ref);

    if ($paid && $order && !$order->is_paid()) {
        $order->payment_complete($payment_ref);
        $order->add_order_note('Paiement Konnect confirme: ' . $payment_ref);
        if ($order->has_status('pending')) {
            $order->update_status('processing');
        }
    }

    return rest_ensure_response(array(
        'payment_ref' => $payment_ref,
        'payment_status' => $payment_status,
        'paid' => $paid,
        'order_id' => $order ? $order->get_id() : null,
        'message' => $paid ? 'Paiement confirme.' : 'Paiement en attente.',
    ));
}

function ecoplat_konnect_find_order_by_payment_ref($payment_ref) {
    if (!function_exists('wc_get_orders')) {
        return null;
    }

    $orders = wc_get_orders(array(
        'limit' => 1,
        'meta_key' => '_ecoplat_konnect_payment_ref',
        'meta_value' => $payment_ref,
    ));

    return $orders ? $orders[0] : null;
}
