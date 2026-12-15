import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/media/app_icon.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: HomeHeaderDelegate(localizations: AppLocalizations.of(context)),
  );
}

class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  const HomeHeaderDelegate({required this.localizations});

  final AppLocalizations localizations;

  @override
  double get minExtent => AppDimensions.mobileHeaderHeight;

  @override
  double get maxExtent => AppDimensions.mobileHeaderHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: AppColors.surfaceApp,
    child: Row(
      children: <Widget>[
        ExcludeSemantics(
          child: ClipOval(
            child: Image.asset(
              AppImages.profileImageTest,
              width: AppDimensions.mobileHeaderHeight,
              height: AppDimensions.mobileHeaderHeight,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              localizations.homeGreeting,
              style: AppTypography.captionRegular.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              localizations.homeUserNameTest,
              style: AppTypography.bodySemiBold,
            ),
          ],
        ),
        const Spacer(),
        Semantics(
          label:
              '${localizations.homeNotificationsLabel} '
              '${localizations.homeNotificationCountTest}',
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: AppDimensions.iconButtonSize,
              child: Stack(
                alignment: AlignmentDirectional.center,
                clipBehavior: Clip.none,
                children: <Widget>[
                  SizedBox.expand(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceWhite,
                        shape: BoxShape.circle,
                        border: AppBorders.all,
                      ),
                      child: Center(
                        child: Stack(
                          alignment: AlignmentDirectional.center,
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            const AppIcon(
                              AppIcons.notification,
                              size: AppDimensions.iconSm,
                              color: AppColors.iconBlack,
                            ),
                            PositionedDirectional(
                              top: -5,
                              end: -5,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: AppSpacing.md,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xxs,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.statusErrorBase,
                                  borderRadius: AppRadius.pill,
                                ),
                                child: Text(
                                  localizations.homeNotificationCountTest,
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.captionXxSmallMedium
                                      .copyWith(color: AppColors.textOnDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  bool shouldRebuild(covariant HomeHeaderDelegate oldDelegate) =>
      localizations != oldDelegate.localizations;
}
