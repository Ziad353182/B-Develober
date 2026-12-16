/// The shared widget library, in one import.
///
/// Screens import this barrel. A screen that reaches past it for a Material
/// widget the library already wraps — a bare `ElevatedButton`, a bare
/// `TextField` — is a screen that will drift from the design, so the barrel is
/// deliberately complete enough that it never has to.
library;

export 'app_bottom_navigation_bar.dart';
export 'app_bottom_sheet.dart';
export 'app_button.dart';
export 'app_card.dart';
export 'app_dialog.dart';
export 'app_dropdown_field.dart';
export 'app_icon_button.dart';
export 'app_keyboard_dismisser.dart';
export 'app_list_tile.dart';
export 'app_loading_indicator.dart';
export 'app_message_state.dart';
export 'app_network_image.dart';
export 'app_scaffold.dart';
export 'app_search_field.dart';
export 'app_selection_controls.dart';
export 'app_shimmer.dart';
export 'app_skeleton.dart';
export 'app_snack_bar.dart';
export 'app_status_banner.dart';
export 'app_status_pill.dart';
export 'app_text_field.dart';
export 'media/app_animated_status_icon.dart';
export 'media/app_icon.dart';
export 'media/app_loading_animation.dart';
export 'offline_toast_listener.dart';
export 'result/app_result_art.dart';
export 'result/app_result_view.dart';
export 'states/view_state_builder.dart';
