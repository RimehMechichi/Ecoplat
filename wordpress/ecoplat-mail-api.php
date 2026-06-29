<?php
/**
 * Plugin Name: Ecoplat Mail API
 * Description: Adds authenticated welcome email and public password reset email endpoints for the Ecoplat mobile app.
 * Version: 1.0.0
 * Author: Ecoplat
 */

if (!defined('ABSPATH')) {
    exit;
}

add_action('rest_api_init', function () {
    register_rest_route('ecoplat/v1', '/mail/welcome', [
        'methods' => 'POST',
        'callback' => 'ecoplat_mail_api_send_welcome',
        'permission_callback' => function () {
            return is_user_logged_in();
        },
    ]);

    register_rest_route('ecoplat/v1', '/mail/password-reset', [
        'methods' => 'POST',
        'callback' => 'ecoplat_mail_api_send_password_reset',
        'permission_callback' => '__return_true',
    ]);
});

function ecoplat_mail_api_send_welcome(WP_REST_Request $request) {
    $user = wp_get_current_user();
    if (!$user || !$user->exists()) {
        return new WP_Error('ecoplat_not_authenticated', 'Authentication required.', ['status' => 401]);
    }

    $display_name = sanitize_text_field($request->get_param('user_name'));
    if ($display_name === '') {
        $display_name = $user->display_name ?: $user->user_login;
    }

    $subject = 'Bienvenue sur Ecoplat';
    $message = sprintf(
        '<p>Bonjour %s,</p><p>Bienvenue sur Ecoplat. Nous sommes heureux de vous revoir.</p><p>A bientot,<br>L equipe Ecoplat</p>',
        esc_html($display_name)
    );

    $sent = wp_mail(
        $user->user_email,
        $subject,
        $message,
        ['Content-Type: text/html; charset=UTF-8']
    );

    if (!$sent) {
        return new WP_Error('ecoplat_mail_failed', 'Unable to send welcome email.', ['status' => 500]);
    }

    return rest_ensure_response([
        'success' => true,
        'message' => 'Welcome email sent.',
    ]);
}

function ecoplat_mail_api_send_password_reset(WP_REST_Request $request) {
    $email_or_login = sanitize_text_field($request->get_param('email'));
    if ($email_or_login === '') {
        $email_or_login = sanitize_text_field($request->get_param('user_login'));
    }

    if ($email_or_login === '') {
        return new WP_Error('ecoplat_missing_email', 'Email is required.', ['status' => 400]);
    }

    $rate_limit = ecoplat_mail_api_rate_limit('password_reset', strtolower($email_or_login));
    if (is_wp_error($rate_limit)) {
        return $rate_limit;
    }

    $result = retrieve_password($email_or_login);

    // Keep the public response generic to avoid revealing whether the account exists.
    if (is_wp_error($result)) {
        return rest_ensure_response([
            'success' => true,
            'message' => 'If the account exists, a reset email has been sent.',
        ]);
    }

    return rest_ensure_response([
        'success' => true,
        'message' => 'If the account exists, a reset email has been sent.',
    ]);
}

function ecoplat_mail_api_rate_limit($action, $identity) {
    $ip = isset($_SERVER['REMOTE_ADDR']) ? sanitize_text_field(wp_unslash($_SERVER['REMOTE_ADDR'])) : 'unknown';
    $key = 'ecoplat_mail_' . md5($action . '|' . $identity . '|' . $ip);
    $count = (int) get_transient($key);

    if ($count >= 5) {
        return new WP_Error(
            'ecoplat_mail_rate_limited',
            'Too many email requests. Please try again later.',
            ['status' => 429]
        );
    }

    set_transient($key, $count + 1, 15 * MINUTE_IN_SECONDS);
    return true;
}
