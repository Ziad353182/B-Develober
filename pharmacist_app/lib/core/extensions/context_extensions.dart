import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_status_colors.dart';

/// Shortcuts for what a widget needs from its [BuildContext].
///
/// `AppLocalizations.of(context).actionRetry` and
/// `Theme.of(context).extension<AppColorsExtension>()!` are both correct and
/// both too long to write in a build method forty times. These read better and,
/// more usefully, give the theme extension one place to be unwrapped: if the
/// extension is ever missing from the theme, the failure is here with a message
/// that says so, not a null dereference in a widget.
extension ContextExtensions on BuildContext {
  /// The translated strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);

  /// Material's own scheme. Prefer [appColors] for anything the design names.
  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textStyles => Theme.of(this).textTheme;

  /// The design's colours: the status families, surfaces, greys and borders
  /// that [ColorScheme] has no slot for.
  AppColorsExtension get appColors {
    final extension = Theme.of(this).extension<AppColorsExtension>();
    assert(
      extension != null,
      'AppColorsExtension is missing from the theme. Build the theme with '
      'AppTheme.light rather than ThemeData(), or a widget reading a status '
      'colour will fail.',
    );
    return extension ?? AppColorsExtension.light();
  }

  /// Whether the current locale lays the interface out right to left.
  ///
  /// Read from [Directionality] rather than from the locale, so a subtree that
  /// deliberately forces a direction — a phone number, a licence code — reports
  /// the direction it is actually in.
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  TextDirection get textDirection => Directionality.of(this);

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// The shortest side of the window, which is what the breakpoints compare
  /// against. See `AppResponsive`.
  double get shortestSide => MediaQuery.sizeOf(this).shortestSide;

  /// Height of the on-screen keyboard, zero when it is closed.
  double get keyboardInset => MediaQuery.viewInsetsOf(this).bottom;

  bool get isKeyboardOpen => keyboardInset > 0;

  /// Whether the user has asked the platform to reduce motion. Honour it: the
  /// loading skeleton stops animating rather than pulsing behind a reader.
  bool get disableAnimations => MediaQuery.disableAnimationsOf(this);

  /// Closes the keyboard without moving focus to another field.
  ///
  /// Call before pushing a route or opening a sheet: a keyboard left open
  /// resizes the new screen as it appears.
  void dismissKeyboard() => FocusScope.of(this).unfocus();
}
