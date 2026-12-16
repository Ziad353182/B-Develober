import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// The shared body of the two screens a submitted registration can land on.
///
/// Both are the same stack in the design — the mint shape, the illustration
/// over it, a status pill, a heading and a sentence — differing in artwork,
/// palette, wording and what sits underneath. One widget so the two cannot
/// drift apart.
class RegistrationResultView extends StatelessWidget {
  const RegistrationResultView({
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
  final RegistrationIllustration illustration;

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

    return RegistrationResultEntrance(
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

/// How a result's artwork behaves once it has arrived.
///
/// The entrance is the same for all of them — the artwork settles, the words
/// follow — and what differs is what happens afterwards.
///
/// The reference is the designer's own `review_pending.gif`: eight frames at
/// 240 ms, **looping**, in which the scene holds still and one element drifts
/// while small accent strokes come and go. That is the house motion for a
/// result screen, so a screen whose artwork is a still image is given the
/// same kind of loop rather than a one-shot gesture — otherwise the two
/// screens of one flow feel like they were built by different people.
enum ResultMotion {
  /// Nothing added. For artwork that already animates itself — the
  /// under-review GIF carries its own motion, and a second animation over it
  /// is noise rather than emphasis.
  settle,

  /// A slow, continuous idle on the same 1920 ms period as the GIF: the
  /// scene breathes and tilts a little, never stopping and never travelling.
  /// For a still illustration that has to sit beside the GIF and read as
  /// part of the same set.
  idle,
}

/// An illustration and the mint shape the design places behind it.
@immutable
class RegistrationIllustration {
  const RegistrationIllustration({
    required this.assetPath,
    required this.semanticLabel,
    required this.width,
    required this.height,
    required this.blobStart,
    required this.blobTop,
    this.gapBelow = AppSpacing.xs,
    this.motion = ResultMotion.settle,
  });

  /// The under-review artwork: the designer's own animated GIF, drawn at the
  /// size the design gives it. Flutter plays an animated GIF from
  /// `Image.asset` without anything else being wired up.
  factory RegistrationIllustration.underReview(String semanticLabel) =>
      RegistrationIllustration(
        assetPath: AppImages.registrationUnderReview,
        semanticLabel: semanticLabel,
        width: 215,
        height: 204,
        blobStart: 0,
        blobTop: -3,
        // The designer's own artwork is an animated GIF, so the screen adds
        // nothing after the entrance: two animations running over each other
        // is noise, not emphasis.
      );

  factory RegistrationIllustration.rejected(String semanticLabel) =>
      RegistrationIllustration(
        assetPath: AppImages.registrationRejected,
        semanticLabel: semanticLabel,
        width: 309,
        height: 206,
        blobStart: 54,
        blobTop: 13,
        gapBelow: AppSpacing.md,
        // A still PNG of the same scene as the under-review GIF — the same
        // documents, shield and magnifier, in red. It gets the looping idle
        // so the two result screens read as one set.
        motion: ResultMotion.idle,
      );

  final String assetPath;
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

  /// What the artwork does once it has arrived.
  final ResultMotion motion;

  /// The shape's own size, the same on both screens.
  static const double blobWidth = 183;
  static const double blobHeight = 175;
}

/// Brings a result on screen, and keeps it alive once it is there.
///
/// Two animations, deliberately separate:
///
/// * **The entrance** runs once. The artwork settles in and the words follow
///   it, which is the order they are read in.
/// * **The idle** loops for as long as the screen is open, on the same
///   1920 ms period as the designer's `review_pending.gif`. It is what makes
///   a still illustration belong beside an animated one. It never travels and
///   never stops on a different value than it started on, so the composition
///   stays where the design puts it.
///
/// Both controllers are created with the state and disposed with it, so
/// arriving at the screen a second time replays the entrance and a rebuild in
/// between does not. The idle is only started for artwork that asks for one,
/// so a screen that does not need a loop is not paying for a ticker.
///
/// Honours the platform's reduce-motion setting: the entrance jumps to its
/// end and the idle never starts.
class RegistrationResultEntrance extends StatefulWidget {
  const RegistrationResultEntrance({
    required this.illustration,
    required this.body,
    super.key,
  });

  final RegistrationIllustration illustration;
  final Widget body;

  @override
  State<RegistrationResultEntrance> createState() =>
      _RegistrationResultEntranceState();
}

class _RegistrationResultEntranceState extends State<RegistrationResultEntrance>
    with TickerProviderStateMixin {
  /// One loop of the designer's GIF: eight frames at 240 ms. Matching it
  /// exactly is the point — the two result screens are seen one after the
  /// other, and two nearly-equal periods read as a mistake.
  static const Duration _idlePeriod = Duration(milliseconds: 1920);

  /// How far the idle tilts and floats. Small enough to be felt rather than
  /// watched, which is what the GIF does.
  static const double _idleRise = 3;
  static const double _idleTilt = 0.012; // radians, about 0.7 degrees

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: _idlePeriod,
  );

  late final Animation<double> _artwork = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _words = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
  );

  bool get _loops => widget.illustration.motion == ResultMotion.idle;

  @override
  void initState() {
    super.initState();
    _entrance.forward();
    if (_loops) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final illustration = widget.illustration;

    if (context.disableAnimations) {
      _entrance.value = 1;
      if (_idle.isAnimating) {
        _idle
          ..stop()
          ..value = 0;
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_entrance, _idle]),
          builder: (context, child) {
            // A full sine over the period: the artwork passes through its
            // resting position twice a loop and ends exactly where it began,
            // so there is no seam when the loop repeats.
            final phase = _idle.value * 2 * math.pi;
            final float = _loops ? -math.sin(phase) * _idleRise : 0.0;
            // A quarter-period behind the float, so the tilt leads into the
            // rise rather than happening with it. Rigid bodies do not bob and
            // turn in step, and the eye knows it.
            final tilt = _loops
                ? math.sin(phase - (math.pi / 2)) * _idleTilt
                : 0.0;

            return Opacity(
              opacity: _artwork.value,
              child: Transform.translate(
                // The idle only begins once the entrance has finished, so the
                // two motions never fight over the same pixels.
                offset: Offset(0, float * _artwork.value),
                child: Transform.rotate(
                  angle: tilt * _artwork.value,
                  // From slightly small, so the artwork arrives rather than
                  // appearing. Never above 1: overshoot on a result screen
                  // reads as celebration, and one of these screens is a
                  // refusal.
                  child: Transform.scale(
                    scale: 0.94 + (0.06 * _artwork.value),
                    child: child,
                  ),
                ),
              ),
            );
          },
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

  final RegistrationIllustration illustration;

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
              width: RegistrationIllustration.blobWidth,
              height: RegistrationIllustration.blobHeight,
              fit: BoxFit.fill,
            ),
          ),
        ),
        Positioned.fill(
          child: Image.asset(
            illustration.assetPath,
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
