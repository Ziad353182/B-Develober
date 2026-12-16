import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';

/// A checkbox with its label, tappable across the whole row.
///
/// A bare checkbox is a 20 pt target beside text that is not tappable, which is
/// a usability bug on a phone and a worse one for anyone with unsteady hands.
/// The row is the control.
class AppCheckboxTile extends StatelessWidget {
  const AppCheckboxTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.enabled = true,
    this.labelStyle,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// A second line explaining what accepting means. Used by the terms checkbox.
  final String? description;

  final bool enabled;

  /// Overrides the label's type. The register screen's terms line is set at
  /// caption size in the design rather than at the row's default, so the
  /// style is a parameter instead of a second component.
  final TextStyle? labelStyle;

  /// How the box sits against the label. Centre it when the label is one
  /// line, as the design draws the terms row.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = enabled && onChanged != null;

    return InkWell(
      onTap: isEnabled ? () => onChanged!(!value) : null,
      borderRadius: AppRadius.allSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          children: <Widget>[
            // The checkbox itself is excluded from semantics and from input:
            // the row reports and handles both, so a screen reader announces
            // one control instead of two.
            //
            // Material draws the box at 18; the design draws it at 24, and
            // `Checkbox` has no size of its own, so it is scaled inside a box
            // of the size the design gives it.
            ExcludeSemantics(
              child: IgnorePointer(
                child: SizedBox.square(
                  dimension: AppDimensions.checkboxSize,
                  child: Center(
                    child: Transform.scale(
                      scale: AppDimensions.checkboxSize / _materialCheckboxSize,
                      child: Checkbox(
                        value: value,
                        onChanged: isEnabled ? (_) {} : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: (labelStyle ?? AppTypography.labelRegular).copyWith(
                      color: isEnabled
                          ? (labelStyle?.color ?? colors.textPrimary)
                          : colors.textDisabled,
                    ),
                  ),
                  if (description != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description!,
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The size Material draws a `Checkbox` at, which is not exposed as a
/// constant by the framework. Only used to scale it up to the design's box.
const double _materialCheckboxSize = 18;

/// A group of radio options.
///
/// Generic over the value for the same reason as [AppDropdownField]. Rendered
/// as a column of rows rather than a dropdown when the design shows the options
/// at once: a pharmacist choosing a rejection reason should see the reasons.
class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    required this.optionLabel,
    this.optionDescription,
    this.enabled = true,
    super.key,
  });

  final List<T> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String Function(T option) optionLabel;

  /// Optional second line per option.
  final String Function(T option)? optionDescription;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = enabled && onChanged != null;

    // `RadioGroup` is the ancestor that owns the selection in current Flutter;
    // each `Radio` only names its own value. The rows below still handle the
    // tap, so the group's own callback is a fallback rather than the path.
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (selected) {
        if (isEnabled && selected != null) {
          onChanged!(selected);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: options
            .map((option) {
              final isSelected = option == value;
              final description = optionDescription?.call(option);

              return InkWell(
                onTap: isEnabled ? () => onChanged!(option) : null,
                borderRadius: AppRadius.allSm,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: IgnorePointer(child: Radio<T>(value: option)),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              optionLabel(option),
                              style:
                                  (isSelected
                                          ? AppTypography.labelSemiBold
                                          : AppTypography.labelRegular)
                                      .copyWith(
                                        color: isEnabled
                                            ? colors.textPrimary
                                            : colors.textDisabled,
                                      ),
                            ),
                            if (description != null) ...<Widget>[
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                description,
                                style: AppTypography.captionRegular.copyWith(
                                  color: colors.textGrey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/// A labelled switch row, for a setting that takes effect immediately.
///
/// Use a switch only when the change applies at once — a notification
/// preference. For something confirmed by a submit button, use
/// [AppCheckboxTile]: a switch that does not take effect until later is a lie.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.enabled = true,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = enabled && onChanged != null;

    return Semantics(
      toggled: value,
      enabled: isEnabled,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: isEnabled ? () => onChanged!(!value) : null,
          borderRadius: AppRadius.allSm,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: AppSpacing.xxs,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: AppTypography.labelRegular.copyWith(
                          color: isEnabled
                              ? colors.textPrimary
                              : colors.textDisabled,
                        ),
                      ),
                      if (description != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          description!,
                          style: AppTypography.captionRegular.copyWith(
                            color: colors.textGrey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IgnorePointer(
                  child: Switch(
                    value: value,
                    onChanged: isEnabled ? (_) {} : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
