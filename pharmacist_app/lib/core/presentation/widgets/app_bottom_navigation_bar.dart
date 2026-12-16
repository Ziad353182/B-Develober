import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// A destination of the bottom navigation bar, in reading order.
enum AppBottomNavDestination { home, cart, prescriptionRequest, account }

/// The app's bottom navigation bar, as the design draws it.
///
/// Four destinations in reading order. The selected one sits in a raised
/// circle that breaks the top edge of the white bar, with a shallow notch
/// curved around it; the circle and notch move to whichever destination is
/// selected. Counts are inputs, not state owned here: the caller passes
/// what its cubits know, and a null or zero count draws no badge.
class AppBottomNavigationBar extends StatefulWidget {
  const AppBottomNavigationBar({
    required this.selectedDestination,
    required this.onDestinationSelected,
    this.cartBadgeCount,
    this.prescriptionBadgeCount,
    super.key,
  });

  final AppBottomNavDestination selectedDestination;
  final ValueChanged<AppBottomNavDestination> onDestinationSelected;

  /// Unread cart items. Drawn only when positive.
  final int? cartBadgeCount;

  /// Requests waiting to be reviewed. Drawn only when positive.
  final int? prescriptionBadgeCount;

  // Measured from the design at 375 wide: a 77 instance, the white bar 66
  // tall starting 11 below the instance top, a 40 circle, icon 24, badge 18.
  // The corner radius is 14; no radius token sits there (md is 16, sm 12).
  static const double _barHeight = 66;
  static const double _barTopY = 11;
  static const double _circleDiameter = 40;
  static const double _cornerRadius = 14;
  static const double _notchHalfWidth = 38;

  // Empty ring between the circle and the notch curve, as the design
  // draws it: the notch arcs around the circle at this distance outside
  // it, so the protruding cap reads against background, not bar white.
  static const double _notchGap = 5;

  // Badge and label metrics from the same measurement: the badge is 18
  // across (see the chip comment above), its start edge sits 5 outside a
  // row glyph and 6 inside the raised disc, and nav labels set at an 18
  // line height.
  static const double _badgeDiameter = 18;
  static const double _rowBadgeStartInset = -5;
  static const double _circleBadgeStartInset = 6;
  static const double _labelLineHeight = 18;

  // The Figma prototype duration is not readable with view access, so the
  // move uses the standard 300ms ease-in-out transition.
  static const Duration _animationDuration = Duration(milliseconds: 300);
  static const Curve _animationCurve = Curves.easeInOut;

  @override
  State<AppBottomNavigationBar> createState() => _AppBottomNavigationBarState();
}

class _AppBottomNavigationBarState extends State<AppBottomNavigationBar> {
  // First centre the circle is built at, so the first frame does not
  // animate from a position that was never on screen.
  double? _centreSeedX;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations =
        <
          ({
            AppBottomNavDestination destination,
            AppIconData icon,
            String label,
            int? badgeCount,
          })
        >[
          (
            destination: AppBottomNavDestination.home,
            icon: AppIcons.home,
            label: l10n.navHome,
            badgeCount: null,
          ),
          (
            destination: AppBottomNavDestination.cart,
            icon: AppIcons.cart,
            label: l10n.navCart,
            badgeCount: widget.cartBadgeCount,
          ),
          (
            destination: AppBottomNavDestination.prescriptionRequest,
            icon: AppIcons.prescription,
            label: l10n.navPrescriptionRequest,
            badgeCount: widget.prescriptionBadgeCount,
          ),
          (
            destination: AppBottomNavDestination.account,
            icon: AppIcons.profile,
            label: l10n.navAccount,
            badgeCount: null,
          ),
        ];
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final selectedIndex = destinations.indexWhere(
      (item) => item.destination == widget.selectedDestination,
    );
    final selectedVisualIndex = isRtl
        ? destinations.length - 1 - selectedIndex
        : selectedIndex;
    final selected = destinations[selectedIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final targetX =
            width * (selectedVisualIndex + 0.5) / destinations.length;
        final beginX = _centreSeedX ??= targetX;

        return SizedBox(
          height:
              AppBottomNavigationBar._barTopY +
              AppBottomNavigationBar._barHeight +
              bottomInset,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: beginX, end: targetX),
            duration: AppBottomNavigationBar._animationDuration,
            curve: AppBottomNavigationBar._animationCurve,
            builder: (context, centreX, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(painter: _BarPainter(centreX: centreX)),
                  ),
                  Positioned(
                    left: centreX - AppBottomNavigationBar._circleDiameter / 2,
                    top: 0,
                    child: _RaisedCircle(
                      icon: selected.icon,
                      badgeCount: selected.badgeCount,
                      onTap: () => widget.onDestinationSelected(
                        widget.selectedDestination,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: AppBottomNavigationBar._barTopY,
                    height: AppBottomNavigationBar._barHeight,
                    child: Row(
                      children: <Widget>[
                        for (final item in destinations)
                          Expanded(
                            child: _NavItem(
                              label: item.label,
                              isSelected:
                                  item.destination ==
                                  widget.selectedDestination,
                              icon: item.icon,
                              badgeCount: item.badgeCount,
                              onTap: () => widget.onDestinationSelected(
                                item.destination,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// One destination: glyph over label, or the label under the raised circle
/// for the selected destination.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.isSelected,
    required this.icon,
    required this.badgeCount,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final AppIconData icon;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The design sets nav labels at 12 with an 18 line height; labelSmall
    // already carries the 12 size, so only weight, height and colour move.
    final labelStyle = AppTypography.labelSmall.copyWith(
      fontWeight: isSelected ? AppFontWeight.semiBold : AppFontWeight.regular,
      height:
          AppBottomNavigationBar._labelLineHeight / AppFontSize.captionLarge,
      color: isSelected ? AppColors.textAccent : AppColors.textLightGrey,
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppBottomNavigationBar._barHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (isSelected)
                // Same slot the other glyphs take, so every label shares a
                // baseline; the circle itself is drawn over the bar edge.
                const SizedBox(height: AppDimensions.iconMd)
              else
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    AppIcon(
                      icon,
                      size: AppDimensions.iconMd,
                      color: AppColors.iconLightGrey,
                    ),
                    if (_showsBadge)
                      PositionedDirectional(
                        top: -AppSpacing.xxs,
                        start: AppBottomNavigationBar._rowBadgeStartInset,
                        child: _Badge(count: badgeCount!),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.xxs),
              // Shrink to the slot instead of truncating: a destination
              // label must stay whole at narrow widths and large text
              // scales, in every locale. At the reference size the label
              // already fits, so nothing scales there.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: labelStyle, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _showsBadge => badgeCount != null && badgeCount! > 0;
}

/// The raised circle the selected destination sits in.
class _RaisedCircle extends StatelessWidget {
  const _RaisedCircle({
    required this.icon,
    required this.badgeCount,
    required this.onTap,
  });

  final AppIconData icon;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showsBadge = badgeCount != null && badgeCount! > 0;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: AppBottomNavigationBar._circleDiameter,
            height: AppBottomNavigationBar._circleDiameter,
            decoration: const BoxDecoration(
              color: AppColors.actionPrimary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: AppIcon(
              icon,
              size: AppDimensions.iconMd,
              color: AppColors.iconWhite,
            ),
          ),
          if (showsBadge)
            PositionedDirectional(
              top: AppSpacing.xxs,
              start: AppBottomNavigationBar._circleBadgeStartInset,
              child: _Badge(count: badgeCount!),
            ),
        ],
      ),
    );
  }
}

/// A count on a destination. Capped so a backlog reads as "many", not 140.
/// Anchored at the start corner as the reference draws it: inset inside
/// the raised disc, overlapping the top corner of a row glyph.
class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppBottomNavigationBar._badgeDiameter,
        minHeight: AppBottomNavigationBar._badgeDiameter,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.actionSecondary,
        borderRadius: AppRadius.allFull,
        border: Border.all(color: AppColors.surfaceWhite),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppTypography.captionSmallSemiBold.copyWith(
          color: AppColors.textOnDark,
        ),
      ),
    );
  }
}

/// The white bar: rounded top corners and a shallow notch around the circle.
class _BarPainter extends CustomPainter {
  const _BarPainter({required this.centreX});

  final double centreX;

  Path _topEdge(Size size) {
    const topY = AppBottomNavigationBar._barTopY;
    const half = AppBottomNavigationBar._notchHalfWidth;
    const corner = AppBottomNavigationBar._cornerRadius;
    // The circle sits at the instance top, so its centre is this far below
    // the bar top edge. The notch arcs around that centre at the circle
    // radius plus the gap, shoulders running flat into the bar top edge.
    const centreBelowTop = AppBottomNavigationBar._circleDiameter / 2 - topY;
    const arcRadius =
        AppBottomNavigationBar._circleDiameter / 2 +
        AppBottomNavigationBar._notchGap;
    final westX = centreX - arcRadius;
    final eastX = centreX + arcRadius;
    const sideY = topY + centreBelowTop;
    const bottomY = sideY + arcRadius;
    // At the edge destinations the full shoulder would overshoot the
    // corner arc; shrink it symmetrically so the curve lands inside.
    var halfEff = half;
    final westLimit = centreX - corner;
    if (westLimit < halfEff) halfEff = westLimit;
    final eastLimit = size.width - centreX - corner;
    if (eastLimit < halfEff) halfEff = eastLimit;
    if (halfEff < arcRadius) halfEff = arcRadius;

    return Path()
      ..moveTo(0, topY + corner)
      ..quadraticBezierTo(0, topY, corner, topY)
      ..lineTo(centreX - halfEff, topY)
      ..quadraticBezierTo(westX, topY, westX, sideY)
      ..quadraticBezierTo(westX, bottomY, centreX, bottomY)
      ..quadraticBezierTo(eastX, bottomY, eastX, sideY)
      ..quadraticBezierTo(eastX, topY, centreX + halfEff, topY)
      ..lineTo(size.width - corner, topY)
      ..quadraticBezierTo(size.width, topY, size.width, topY + corner);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final top = _topEdge(size);
    final body = Path.from(top)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas
      ..drawPath(body, Paint()..color = AppColors.surfaceWhite)
      ..drawPath(
        top,
        Paint()
          ..color = AppColors.borderDefault
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.dividerThickness,
      );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) => oldDelegate.centreX != centreX;
}
