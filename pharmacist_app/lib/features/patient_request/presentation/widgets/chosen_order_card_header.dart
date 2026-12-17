import 'package:material_ui/material_ui.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';

/// A card heading: a tinted icon tile beside the title and its subtitle.
class ChosenOrderCardHeader extends StatelessWidget {
  const ChosenOrderCardHeader({
    required this.icon,
    required this.title,
    this.subtitle,
    super.key,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;

  // The heading tile is 32 in the design; no dimension token covers it.
  static const double _tileSize = 32;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: <Widget>[
        Container(
          width: _tileSize,
          height: _tileSize,
          decoration: const BoxDecoration(
            color: AppColors.primary200,
            borderRadius: AppRadius.allSm,
          ),
          child: Center(
            child: AppIcon(
              icon,
              size: AppDimensions.iconXs,
              color: colors.iconAccent,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.subtitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (subtitle case final subtitle?)
                Text(
                  subtitle,
                  style: AppTypography.captionSmall.copyWith(
                    color: colors.textGrey,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
