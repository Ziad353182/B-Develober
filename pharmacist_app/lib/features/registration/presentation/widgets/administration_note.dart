import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// What the reviewer wrote when they sent a registration back.
///
/// Close to `AppStatusBanner` and deliberately not it: the design gives this
/// block no icon, sets its body in the ordinary text colour rather than the
/// status's, and pads it wider than tall. Bending the banner into those three
/// shapes would make every other banner in the app configurable for the sake
/// of one screen.
///
/// The note is written by the administration. It is displayed as it arrives,
/// never parsed and never summarised.
class AdministrationNote extends StatelessWidget {
  const AdministrationNote({
    required this.title,
    required this.note,
    super.key,
  });

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final palette = AppStatus.error.resolve(context);

    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: AppRadius.card,
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: AppTypography.captionSemiBold.copyWith(
                color: palette.foreground,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              note,
              style: AppTypography.labelRegular.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
