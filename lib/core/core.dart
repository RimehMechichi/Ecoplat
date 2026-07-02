// lib/core/core.dart
// Export all core functionality

// Constants
export 'constants/app_constants.dart';
export 'constants/app_dimensions.dart';
export 'constants/app_strings.dart';
export 'constants/app_routes.dart';
export 'constants/auth_local_storage.dart';
// Theme
export 'theme/app_colors.dart';
export 'theme/app_theme.dart';
export 'theme/theme_notifier.dart';
export 'theme/app_text_styles.dart';

// Errors
export 'errors/failure.dart';
export 'errors/app_exceptions.dart';

// Network
export 'network/api_client.dart';
export 'network/error_handler.dart';

// Services
export 'services/snackbar_service.dart';
export 'services/dialog_service.dart';
export 'services/connectivity_service.dart';
export 'services/localization_service.dart';

// Utils
export 'utils/logger.dart';
export 'utils/validators.dart';
export 'utils/distance.dart';
export 'utils/parsing_helpers.dart';
export 'utils/demo_data.dart';
export 'utils/responsive_utils.dart';
export 'utils/image_picker_helper.dart';
export 'utils/network_utils.dart';

// Extensions
export 'extensions/date_extensions.dart';
export 'extensions/dates.dart';
export 'extensions/payment_method_extensions.dart';

// Widgets
export 'widgets/bottom_sheet_widget.dart';
export 'widgets/empty_state_widget.dart';
export 'widgets/error_state_widget.dart';
export 'widgets/index.dart';
export 'widgets/shimmer_loading.dart';
export 'widgets/custom_text_field.dart';
export 'widgets/loading_widget.dart';

// Providers
export 'providers/providers.dart';
export 'nav_index_provider.dart';
export 'providers/payment_methods_provider.dart';
export 'notifications_notifier.dart';

//------------------------------
//          Components
//------------------------------
export '../components/app_cached_image.dart';
export '../components/category_box.dart';
export '../components/category_tag.dart';
export '../components/dot_indicators.dart';
export '../components/price_range_and_food_type.dart';
export '../components/rating.dart';
export '../components/rating_with_counter.dart';
export '../components/search_textfield.dart';
export '../components/status_tag.dart';
export '../components/welcome_text.dart';

//Scalton
export '../components/scalton/big_card_image_slide_scalton.dart';
export '../components/scalton/medium_card_scalton.dart';
export '../components/scalton/scalton_line.dart';
export '../components/scalton/scalton_rounded_container.dart';
export '../components/scalton/section_title.dart';

//Buttons
export '../components/buttons/custom_button.dart';
export '../components/buttons/fitted_button.dart';
export '../components/buttons/primary_button.dart';
export '../components/buttons/socal_button.dart';

//Cards
export '../components/cards/big/big_card_image.dart';
export '../components/cards/big/big_card_image_slide.dart';
export '../components/cards/big/restaurant_info_big_card.dart';
export '../components/cards/iteam_card.dart';
export '../components/cards/medium/restaurant_info_medium_card.dart';
