import 'package:material_ui/material_ui.dart';

import '../../theme/tokens/tokens.dart';

class AppImageCarousel extends StatefulWidget {
  const AppImageCarousel({
    required this.imagePaths,
    required this.aspectRatio,
    super.key,
  });

  final List<String> imagePaths;
  final double aspectRatio;

  @override
  State<AppImageCarousel> createState() => _AppImageCarouselState();
}

class _AppImageCarouselState extends State<AppImageCarousel> {
  int _currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pageIndicators = List<Widget>.generate(widget.imagePaths.length, (
      index,
    ) {
      final isActive = index == _currentPageIndex;

      return Container(
        width: AppDimensions.pageDotSize,
        height: AppDimensions.pageDotSize,
        decoration: BoxDecoration(
          color: isActive ? AppColors.actionPrimary : AppColors.primary200,
          shape: BoxShape.circle,
        ),
      );
    });

    return Column(
      children: <Widget>[
        // Image carousel
        AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: ClipRRect(
            borderRadius: AppRadius.card,
            child: PageView.builder(
              itemCount: widget.imagePaths.length,
              onPageChanged: (pageIndex) {
                setState(() => _currentPageIndex = pageIndex);
              },
              itemBuilder: (context, index) =>
                  Image.asset(widget.imagePaths[index], fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        // Page indicators
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xxs,
          children: pageIndicators,
        ),
      ],
    );
  }
}
