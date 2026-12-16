import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/upload/upload_file.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import 'dashed_border.dart';

/// The box the pharmacist attaches their practice licence through.
///
/// The empty state is drawn from the design. **The attached state is not in
/// the design file** — it draws the empty box and nothing else — so what is
/// below is the smallest thing that answers the two questions a form has to
/// answer once a file is on it: what did I attach, and how do I change it.
/// It reuses the same box, the same radius and the same type as the state
/// beside it, and it is the first thing to replace when the design covers it.
class LicenceUploadField extends StatelessWidget {
  const LicenceUploadField({
    required this.document,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  /// What is attached, or null.
  final UploadFile? document;

  /// The picker is open. The box reports it rather than the whole form.
  final bool isPicking;

  final VoidCallback onPick;
  final VoidCallback onRemove;

  /// A message from the backend naming the licence file.
  final String? errorText;

  /// False while the form is submitting. Swapping the attachment after the
  /// request has left would change what the screen claims was sent and
  /// nothing else.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final attached = document;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          label: attached == null
              ? l10n.registrationLicenceUploadTitle
              : '${l10n.registrationLicenceUploadSelected}: ${attached.filename}',
          child: ExcludeSemantics(
            child: Material(
              color: colors.surfaceWhite,
              borderRadius: AppRadius.field,
              child: InkWell(
                onTap: isPicking || !enabled ? null : onPick,
                borderRadius: AppRadius.field,
                child: DashedRoundedBorder(
                  color: errorText == null
                      ? colors.borderStrong
                      : colors.error.base,
                  radius: AppRadius.field,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.lg,
                    ),
                    child: isPicking
                        ? const _PickingState()
                        : attached == null
                        ? const _EmptyState()
                        : _AttachedState(
                            document: attached,
                            onRemove: enabled ? onRemove : null,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            errorText!,
            style: AppTypography.captionRegular.copyWith(
              color: colors.error.foreground,
            ),
          ),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppIcon(
          AppIcons.camera,
          size: AppDimensions.iconLg,
          color: colors.iconAccent,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.registrationLicenceUploadTitle,
          textAlign: TextAlign.center,
          style: AppTypography.labelSemiBold.copyWith(color: colors.textAccent),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.registrationLicenceUploadFormats,
          textAlign: TextAlign.center,
          style: AppTypography.captionRegular.copyWith(color: colors.textGrey),
        ),
      ],
    );
  }
}

/// Occupies the same height as the empty state so the form does not jump
/// while the picker is open.
class _PickingState extends StatelessWidget {
  const _PickingState();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: AppDimensions.iconLg + AppSpacing.xs + 20 + AppSpacing.xs + 18,
    child: Center(child: AppLoadingIndicator()),
  );
}

class _AttachedState extends StatelessWidget {
  const _AttachedState({required this.document, required this.onRemove});

  final UploadFile document;

  /// Null while the form is submitting, which greys the remove button out.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    return Row(
      children: <Widget>[
        AppIcon(
          AppIcons.fileText,
          size: AppDimensions.iconLg,
          color: colors.iconAccent,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                document.filename,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSemiBold.copyWith(
                  color: colors.textAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.registrationLicenceUploadChange,
                style: AppTypography.captionRegular.copyWith(
                  color: colors.textGrey,
                ),
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: AppIcons.close,
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
          iconSize: AppDimensions.iconSm,
          iconColor: colors.iconGrey,
          onPressed: onRemove,
        ),
      ],
    );
  }
}
