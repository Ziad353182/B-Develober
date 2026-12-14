import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// A labelled select field.
///
/// Generic over the value rather than over a string, so a screen chooses a
/// `Warehouse` and not the warehouse's name: the label is for the user and the
/// value is for the code, and conflating them is how a selection survives
/// translation as the wrong record.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.itemLabel,
    this.hint,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.isRequired = false,
    super.key,
  });

  final String label;
  final List<T> items;

  /// The current selection, or `null` when nothing is chosen.
  final T? value;

  /// `null` disables the field.
  final ValueChanged<T?>? onChanged;

  /// How a value is written for the user. Passed in because the text is
  /// usually translated, and a `toString` on a model is not.
  final String Function(T item) itemLabel;

  final String? hint;
  final String? errorText;
  final String? helperText;
  final bool enabled;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = enabled && onChanged != null && items.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text.rich(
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
            color: isEnabled ? colors.textSecondary : colors.textDisabled,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<T>(
          initialValue: value,
          onChanged: isEnabled ? onChanged : null,
          isExpanded: true,
          icon: AppIcon(
            AppIcons.expand,
            color: isEnabled ? colors.textGrey : colors.textDisabled,
          ),
          // Matches the design's field radius: the default menu is square.
          borderRadius: AppRadius.field,
          dropdownColor: colors.surfaceWhite,
          style: AppTypography.labelRegular.copyWith(color: colors.textPrimary),
          hint: Text(
            hint ?? context.l10n.actionSelect,
            style: AppTypography.labelRegular.copyWith(
              color: colors.textLightGrey,
            ),
          ),
          decoration: InputDecoration(
            errorText: errorText,
            helperText: helperText,
            helperMaxLines: 2,
            fillColor: isEnabled ? colors.surfaceWhite : colors.surfaceGrey,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    itemLabel(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}
