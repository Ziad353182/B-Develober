import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../extensions/context_extensions.dart';
import '../../../theme/tokens/tokens.dart';
import '../widgets.dart';

/// The shared body of the two screens a submitted registration can land on.
///
/// Both are the same stack in the design — the mint shape, the illustration
/// over it, a status pill, a heading and a sentence — differing in artwork,
/// palette, wording and what sits underneath. One widget so the two cannot
/// drift apart.
class AppResultView extends StatelessWidget {
  const AppResultView({
    required this.illustration,
    required this.pillLabel,
    required this.status,
    required this.title,
    required this.message,
    this.messageMaxWidth,
    this.footer,
    super.key,
  });

  /// The artwork and the offset the design gives the shape behind it.
  final AppResultIllustration illustration;

  final String pillLabel;
  final AppStatus status;
  final String title;
  final String message;

  /// The design sets the rejected screen's sentence in a narrower column than
  /// the one under review. Null means the full content width.
  final double? messageMaxWidth;

  /// Anything the design puts below the sentence — the administration's note
  /// on the rejected screen.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.headingSmall.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.labelRegular.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );

    return AppResultEntrance(
      illustration: illustration,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppStatusPill(label: pillLabel, status: status, showDot: true),
          const SizedBox(height: AppSpacing.md),
          if (messageMaxWidth == null)
            heading
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: messageMaxWidth!),
              child: heading,
            ),
          if (footer != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// An illustration and the mint shape the design places behind it.
@immutable
class AppResultIllustration {
  const AppResultIllustration({
    required this.assetPath,
    required this.semanticLabel,
    required this.width,
    required this.height,
    required this.blobStart,
    required this.blobTop,
    this.gapBelow = AppSpacing.xs,
    this.stillAssetPath,
    this.status,
    this.glyph,
  });

  /// The under-review artwork: the designer's own animated GIF, drawn at the
  /// size the design gives it. Flutter plays an animated GIF from
  /// `Image.asset` without anything else being wired up.
  factory AppResultIllustration.underReview(String semanticLabel) =>
      AppResultIllustration(
        assetPath: AppImages.registrationUnderReview,
        stillAssetPath: AppImages.registrationUnderReviewStill,
        semanticLabel: semanticLabel,
        width: 215,
        height: 204,
        blobStart: 0,
        blobTop: -3,
        // The designer's own artwork is an animated GIF, so the screen adds
        // nothing after the entrance: two animations running over each other
        // is noise, not emphasis.
      );

  factory AppResultIllustration.rejected(String semanticLabel) =>
      AppResultIllustration(
        assetPath: AppImages.registrationRejected,
        stillAssetPath: AppImages.registrationRejectedStill,
        semanticLabel: semanticLabel,
        width: 309,
        height: 206,
        blobStart: 54,
        blobTop: 13,
        gapBelow: AppSpacing.md,
        // Its own GIF now, on the same 1920 ms loop as the under-review
        // artwork, so the screen adds nothing after the entrance.
      );

  /// The signed-in artwork.
  ///
  /// The blob sits behind it the way it does on the other two result screens;
  /// the offsets differ because this scene is squarer than either of them.
  factory AppResultIllustration.signedIn(String semanticLabel) =>
      AppResultIllustration(
        assetPath: AppImages.authScene,
        status: AppStatus.success,
        glyph: AppResultGlyph.check,
        semanticLabel: semanticLabel,
        width: 186,
        height: 176,
        blobStart: 0,
        blobTop: -4,
        gapBelow: AppSpacing.md,
      );

  /// The password-recovery request was accepted.
  ///
  /// Its own state rather than [signedIn]: nobody has signed in, and showing
  /// the sign-in artwork for a reset request tells the pharmacist something
  /// that did not happen. Informational rather than success-coloured,
  /// because the request was received — the password has not changed.
  factory AppResultIllustration.requestReceived(String semanticLabel) =>
      AppResultIllustration(
        assetPath: AppImages.authScene,
        status: AppStatus.info,
        glyph: AppResultGlyph.clock,
        semanticLabel: semanticLabel,
        width: 186,
        height: 176,
        blobStart: 0,
        blobTop: -4,
        gapBelow: AppSpacing.md,
      );

  final String assetPath;

  /// When set, the artwork is still and `AppResultArt` draws the motion over
  /// it — an arriving badge whose glyph strokes itself in, coloured by
  /// [status]. [stillAssetPath] is then unused, because the scene never
  /// moves on its own and has nothing to fall back to.
  final AppStatus? status;
  final AppResultGlyph? glyph;

  /// The resting frame to draw instead of [assetPath] when the platform asks
  /// for reduced motion.
  ///
  /// A GIF has no pause: `Image.asset` plays it for as long as it is on
  /// screen, whatever the setting says. Without a still, a screen that honours
  /// reduce-motion everywhere else would still have one thing looping in the
  /// middle of it. Null for artwork that does not move.
  final String? stillAssetPath;

  final String semanticLabel;

  /// Measured from the design file. Component sizes, not steps on a scale,
  /// which is why they are written here rather than added to `AppDimensions`:
  /// nothing but this illustration is ever this size.
  final double width;
  final double height;

  /// Where the shape sits behind the artwork, from the leading edge and the
  /// top of the artwork's box. Directional, so the composition mirrors with
  /// the interface rather than sliding to the wrong side in English.
  final double blobStart;
  final double blobTop;

  /// The gap the design leaves between the artwork and the pill below it.
  final double gapBelow;

  /// The shape's own size, the same on every result screen.
  static const double blobWidth = 183;
  static const double blobHeight = 175;
}

/// Brings a result on screen.
///
/// The artwork settles in and the words follow it, which is the order they are
/// read in. Nothing is added after that: the result illustrations are animated
/// files that carry their own looping motion, and a second animation over one
/// of them is noise rather than emphasis.
///
/// The controller is created with the state and disposed with it, so arriving
/// at the screen a second time replays the entrance and a rebuild in between
/// does not.
///
/// Honours the platform's reduce-motion setting: the entrance jumps to its end
/// and `_BlobbedIllustration` swaps each clip for its resting frame.
class AppResultEntrance extends StatefulWidget {
  const AppResultEntrance({
    required this.illustration,
    required this.body,
    super.key,
  });

  final AppResultIllustration illustration;
  final Widget body;

  @override
  State<AppResultEntrance> createState() => _AppResultEntranceState();
}

class _AppResultEntranceState extends State<AppResultEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  late final Animation<double> _artwork = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _words = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final illustration = widget.illustration;

    if (context.disableAnimations) {
      _entrance.value = 1;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedBuilder(
          animation: _artwork,
          builder: (context, child) => Opacity(
            opacity: _artwork.value,
            // From slightly small, so the artwork arrives rather than
            // appearing. Never above 1: overshoot on a result screen reads as
            // celebration, and one of these screens is a refusal.
            child: Transform.scale(
              scale: 0.94 + (0.06 * _artwork.value),
              child: child,
            ),
          ),
          child: _BlobbedIllustration(illustration: illustration),
        ),
        SizedBox(height: illustration.gapBelow),
        AnimatedBuilder(
          animation: _words,
          builder: (context, child) => Opacity(
            opacity: _words.value,
            child: Transform.translate(
              offset: Offset(0, AppSpacing.sm * (1 - _words.value)),
              child: child,
            ),
          ),
          child: widget.body,
        ),
      ],
    );
  }
}

class _BlobbedIllustration extends StatelessWidget {
  const _BlobbedIllustration({required this.illustration});

  final AppResultIllustration illustration;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: illustration.width,
    height: illustration.height,
    child: Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        PositionedDirectional(
          start: illustration.blobStart,
          top: illustration.blobTop,
          child: ExcludeSemantics(
            child: SvgPicture.asset(
              AppImages.resultBlob,
              width: AppResultIllustration.blobWidth,
              height: AppResultIllustration.blobHeight,
              fit: BoxFit.fill,
            ),
          ),
        ),
        if (illustration.glyph != null)
          Positioned.fill(
            child: AppResultArt(
              assetPath: illustration.assetPath,
              status: illustration.status ?? AppStatus.info,
              glyph: illustration.glyph!,
              width: illustration.width,
              height: illustration.height,
              semanticLabel: illustration.semanticLabel,
            ),
          )
        else
          Positioned.fill(
            child: Image.asset(
              context.disableAnimations && illustration.stillAssetPath != null
                  ? illustration.stillAssetPath!
                  : illustration.assetPath,
              // The artwork is wider than it is tall in the file and is drawn
              // to the box's width; `fitWidth` reproduces the crop the design
              // applies, and the box clips the rest.
              fit: BoxFit.fitWidth,
              semanticLabel: illustration.semanticLabel,
            ),
          ),
      ],
    ),
  );
}
