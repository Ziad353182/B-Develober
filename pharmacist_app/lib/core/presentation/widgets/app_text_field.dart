import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_icon_button.dart';
import 'media/app_icon.dart';

/// A labelled text field.
///
/// The label sits **above** the box rather than floating inside it. The design
/// does it that way, and it also avoids a problem specific to this app: a
/// floating Arabic label animating into a 48 pt box clips its descenders, and
/// the same label in English does not — so the two languages would need
/// different box heights.
///
/// Direction is left to the locale, with one exception. [forceLtr] renders the
/// text left to right inside an otherwise right-to-left screen, for a phone
/// number, a licence code or an IBAN: those are read left to right in Arabic
/// too, and a `+20` typed into an RTL field ends up displayed at the wrong end.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.forceLtr = false,
    this.focusNode,
    this.isRequired = false,
    super.key,
  }) : assert(
         controller == null || initialValue == null,
         'Pass a controller or an initialValue, not both: the controller would '
         'overwrite the initial value on the first build.',
       );

  /// Shown above the box. Also the screen reader's label for the field.
  final String label;

  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;

  /// Guidance shown under the box, replaced by [errorText] when there is one.
  final String? helperText;

  /// A message from outside the field — a `ValidationFailure` naming this
  /// field. Takes precedence over [validator], because the backend's verdict
  /// outranks the client's guess.
  final String? errorText;

  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final AppIconData? prefixIcon;

  /// A control at the trailing edge: a reveal toggle, a unit, a clear button.
  final Widget? suffix;

  /// Renders the value left to right whatever the interface direction is. See
  /// the class comment.
  final bool forceLtr;

  final FocusNode? focusNode;

  /// Marks the label with an asterisk. Presentation only — the rule itself
  /// belongs to [validator] and, ultimately, to the backend.
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      obscureText: obscureText,
      style: AppTypography.labelRegular.copyWith(
        color: enabled ? colors.textPrimary : colors.textDisabled,
      ),
      // `ltr` only when asked for; otherwise `null` so the field inherits the
      // ambient direction and follows a language switch.
      textDirection: forceLtr ? TextDirection.ltr : null,
      textAlign: forceLtr && context.isRtl ? TextAlign.right : TextAlign.start,
      decoration: InputDecoration(
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        // Fixed, so a field that gains an error does not resize the form.
        helperMaxLines: 2,
        counterText: '',
        fillColor: enabled ? colors.surfaceWhite : colors.surfaceGrey,
        prefixIcon: prefixIcon == null
            ? null
            : AppIcon(
                prefixIcon!,
                size: AppDimensions.iconSm,
                color: colors.textGrey,
              ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: AppDimensions.iconMd + AppSpacing.md,
          minHeight: AppDimensions.iconMd,
        ),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(
          minWidth: AppDimensions.minTapTarget,
          minHeight: AppDimensions.minTapTarget,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FieldLabel(label: label, isRequired: isRequired, enabled: enabled),
        const SizedBox(height: AppSpacing.xs),
        field,
      ],
    );
  }
}

/// A password field with a reveal toggle.
///
/// Separate from [AppTextField] because the toggle has state, and because a
/// password field has several details that must not be forgotten: no
/// autocorrect, no suggestions, and a keyboard that does not learn the word.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.autofocus = false,
    this.isRequired = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool autofocus;
  final bool isRequired;
  final FocusNode? focusNode;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      hint: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      isRequired: widget.isRequired,
      focusNode: widget.focusNode,
      obscureText: _isObscured,
      // A password is never Arabic script in practice, and an RTL password
      // field puts the caret at the wrong end of the dots.
      forceLtr: true,
      keyboardType: TextInputType.visiblePassword,
      suffix: AppIconButton(
        icon: _isObscured ? AppIcons.passwordShow : AppIcons.passwordHide,
        tooltip: _isObscured
            ? l10n.actionShowPassword
            : l10n.actionHidePassword,
        iconSize: AppDimensions.iconSm,
        iconColor: context.appColors.iconGrey,
        onPressed: () => setState(() => _isObscured = !_isObscured),
      ),
    );
  }
}

/// The label above a field, shared by every field in the library.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    required this.isRequired,
    required this.enabled,
  });

  final String label;
  final bool isRequired;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Text.rich(
      TextSpan(
        text: label,
        children: isRequired
            ? <InlineSpan>[
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.error.base),
                ),
              ]
            : null,
      ),
      style: AppTypography.captionMedium.copyWith(
        color: enabled ? colors.textSecondary : colors.textDisabled,
      ),
    );
  }
}
