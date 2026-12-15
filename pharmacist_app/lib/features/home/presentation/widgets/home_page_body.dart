import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/layout/app_responsive.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import 'home_header.dart';
import 'home_search_section.dart';

class HomePageBody extends StatelessWidget {
  const HomePageBody({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: <Widget>[
      const SliverToBoxAdapter(child: SizedBox(height: 19)),
      // Header
      SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: context.screenHorizontalPadding,
        ),
        sliver: const HomeHeader(),
      ),
      // Search
      SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: context.screenHorizontalPadding,
        ),
        sliver: const HomeSearchSection(),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
      // Promotional banner
      SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: context.screenHorizontalPadding,
        ),
        sliver: const SliverToBoxAdapter(
          child: AppImageCarousel(
            imagePaths: <String>[
              AppImages.adImageTest,
              AppImages.adImageTest,
              AppImages.adImageTest,
              AppImages.adImageTest,
            ],
            aspectRatio: 343 / 152,
          ),
        ),
      ),
    ],
  );
}
