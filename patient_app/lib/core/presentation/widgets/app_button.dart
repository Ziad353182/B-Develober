import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/app_status_colors.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// What a button says about the action it performs.
enum AppButtonVariant {
  /// The one thing the screen is for. At most one per screen.
  filled,

  /// A real alternative to the filled action, on the same screen.
  outline,

  /// A tertiary action: "skip", "not now". Carries no box.
  text,

  /// Destructive and irreversible. Deliberately separate from [filled] so a
  /// screen cannot make "delete" the inviting green one by accident.
  danger,
}

/// The heights the design defines.
enum AppButtonSize {
  large(AppDimensions.buttonHeightLarge, AppTypography.buttonLarge),
  medium(AppDimensions.buttonHeightMedium, AppTypography.buttonMedium),
  small(AppDimensions.buttonHeightSmall, AppTypography.buttonSmall);

  const AppButtonSize(this.height, this.textStyle);

  final double height;
  final TextStyle textStyle;

  /// Icon size that sits correctly beside this size's text.
  double get iconSize => switch (this) {
    AppButtonSize.large => AppDimensions.iconSm,
    AppButtonSize.medium => AppDimensions.iconSm,
    AppButtonSize.small => AppDimensions.iconXs,
  };
}

/// The application's button.
///
/// Every button in the app is this widget. It exists so three things are not
/// decided per screen: which colour a variant is, how tall a size is, and what
/// happens while the action is in flight.
///
/// The loading state is the part worth reading. When [isLoading] is true the
/// label is replaced by a spinner **and [onPressed] is detached**, so a second
/// tap cannot start the action again. A button that merely looks busy while
/// still accepting taps is how one order gets accepted twice, and the
/// idempotency key only protects the pharmacy when the two requests are the
/// same request — two taps are two requests with two keys.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isEnabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    super.key,
  });

  /// A filled button, the default.
  const AppButton.filled({
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isEnabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    super.key,
  }) : variant = AppButtonVariant.filled;

  const AppButton.outline({
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isEnabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    super.key,
  }) : variant = AppButtonVariant.outline;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isEnabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.text;

  /// A destructive action. Spelled out at the call site so a reviewer sees it.
  const AppButton.danger({
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isEnabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    super.key,
  }) : variant = AppButtonVariant.danger;

  final String label;

  /// `null` disables the button, as everywhere in Flutter.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Shows a spinner and blocks taps. See the class comment.
  final bool isLoading;

  /// Disables the button while keeping [onPressed] readable at the call site,
  /// for a form that enables its submit from a validity flag.
  final bool isEnabled;

  final AppIconData? leadingIcon;
  final AppIconData? trailingIcon;

  /// Whether the button fills the width it is given. True for the primary
  /// action at the bottom of a page, false for a button inside a row.
  final bool expand;

  bool get _isInteractive => isEnabled && !isLoading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(context.appColors);

    final button = SizedBox(
      height: size.height,
      width: expand ? double.infinity : null,
      child: Material(
        color: style.background,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.button,
          side: style.border,
        ),
        child: InkWell(
          // Detached while loading: the whole point of the state.
          onTap: _isInteractive ? onPressed : null,
          borderRadius: AppRadius.button,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.buttonHorizontalPadding,
            ),
            child: Center(child: _content(style)),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _isInteractive,
      label: label,
      child: ExcludeSemantics(child: button),
    );
  }

  Widget _content(_ButtonStyle style) {
    if (isLoading) {
      // Sized to the text so the button does not change height mid-action.
      final indicatorSize = size.textStyle.fontSize ?? AppDimensions.iconXs;
      return SizedBox(
        height: indicatorSize,
        width: indicatorSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(style.foreground),
        ),
      );
    }

    final labelWidget = Text(
      label,
      style: size.textStyle.copyWith(color: style.foreground),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (leadingIcon == null && trailingIcon == null) {
      return labelWidget;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (leadingIcon != null) ...<Widget>[
          AppIcon(leadingIcon!, size: size.iconSize, color: style.foreground),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(child: labelWidget),
        if (trailingIcon != null) ...<Widget>[
          const SizedBox(width: AppSpacing.xs),
          AppIcon(trailingIcon!, size: size.iconSize, color: style.foreground),
        ],
      ],
    );
  }

  /// Colours for the variant, with one disabled treatment for all of them.
  ///
  /// Takes the palette rather than reading [AppColors] directly, so the button
  /// follows the theme: these are the same values today, but a second palette
  /// would otherwise leave every button on the old one.
  _ButtonStyle _styleFor(AppColorsExtension colors) {
    if (!_isInteractive && !isLoading) {
      return _ButtonStyle(
        background: colors.surfaceGrey,
        foreground: colors.textDisabled,
        border: BorderSide.none,
      );
    }

    return switch (variant) {
      AppButtonVariant.filled => _ButtonStyle(
        background: colors.actionPrimary,
        foreground: colors.textOnDark,
        border: BorderSide.none,
      ),
      AppButtonVariant.outline => _ButtonStyle(
        background: colors.surfaceWhite,
        foreground: colors.textAccent,
        border: AppBorders.sideBrandHairline,
      ),
      AppButtonVariant.text => _ButtonStyle(
        // A primitive, not a palette colour: "paint nothing" is not themeable.
        background: AppColors.transparent,
        foreground: colors.textAccent,
        border: BorderSide.none,
      ),
      AppButtonVariant.danger => _ButtonStyle(
        background: colors.error.base,
        foreground: colors.textOnDark,
        border: BorderSide.none,
      ),
    };
  }
}

/// The three colours a button needs, resolved together.
@immutable
class _ButtonStyle {
  const _ButtonStyle({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final BorderSide border;
}
