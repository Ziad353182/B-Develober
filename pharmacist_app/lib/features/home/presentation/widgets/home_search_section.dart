import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';

class HomeSearchSection extends StatelessWidget {
  const HomeSearchSection({super.key});

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: HomeSearchSectionDelegate(
      localizations: AppLocalizations.of(context),
    ),
  );
}

class HomeSearchSectionDelegate extends SliverPersistentHeaderDelegate {
  const HomeSearchSectionDelegate({required this.localizations});

  final AppLocalizations localizations;

  @override
  double get minExtent => AppDimensions.searchFieldHeight + AppSpacing.xl;

  @override
  double get maxExtent => AppDimensions.searchFieldHeight + AppSpacing.xl;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: AppColors.surfaceApp,
    child: Column(
      children: <Widget>[
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(
              child: AppSearchField(
                hint: localizations.homeSearchHint,
                onSearch: (_) {},
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const ExcludeSemantics(
              child: SizedBox.square(
                dimension: AppDimensions.iconButtonSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBrand,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(
                      AppIcons.checklist,
                      size: AppDimensions.iconSm,
                      color: AppColors.iconWhite,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  bool shouldRebuild(covariant HomeSearchSectionDelegate oldDelegate) =>
      localizations != oldDelegate.localizations;
}
