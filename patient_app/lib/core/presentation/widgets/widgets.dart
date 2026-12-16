/// The shared widget library, in one import.
///
/// Screens import this barrel. A screen that reaches past it for a Material
/// widget the library already wraps — a bare `ElevatedButton`, a bare
/// `TextField` — is a screen that will drift from the design, so the barrel
/// is deliberately complete enough that it never has to.
library;

export 'app_button.dart';
export 'app_card.dart';
export 'app_icon_button.dart';
export 'app_message_state.dart';
export 'app_scaffold.dart';
export 'app_skeleton.dart';
export 'app_status_banner.dart';
export 'app_status_pill.dart';
export 'media/app_animated_status_icon.dart';
export 'media/app_icon.dart';
