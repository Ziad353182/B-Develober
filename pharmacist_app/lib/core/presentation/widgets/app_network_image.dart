import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_shimmer.dart';
import 'media/app_icon.dart';

/// An image loaded over the network, with its three states handled.
///
/// Loading shows a skeleton the size of the final image, so the layout does not
/// jump when it arrives. A failure shows a neutral placeholder rather than
/// Flutter's exception box — a broken product photograph must not look like a
/// crash. And both are sized, so a list of cards keeps its rhythm whatever the
/// network does.
///
/// A URL beginning with [assetScheme] is a bundled test asset instead of a
/// network address, so mock repositories can fill image slots through the same
/// `imageUrl` fields a backend will later populate.
///
/// **No disk cache.** Flutter's `Image.network` caches in memory for the
/// session and this widget adds nothing on top. An image in this app may be a
/// prescription, and a prescription must never be written to the device.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.allSm,
    this.semanticLabel,
    super.key,
  });

  /// A square image, for a thumbnail in a list row.
  const AppNetworkImage.square({
    required this.url,
    required double size,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.allSm,
    this.semanticLabel,
    super.key,
  }) : height = size,
       width = size;

  /// Scheme marking a bundled asset path inside [url].
  static const String assetScheme = 'asset://';

  /// `null` or empty renders the placeholder without attempting a request.
  final String? url;

  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius borderRadius;

  /// Describes the image for a screen reader. Pass `null` for a decorative
  /// image so it is skipped rather than announced as "image".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final address = url;
    if (address == null || address.isEmpty) {
      return _placeholder(context);
    }

    if (address.startsWith(assetScheme)) {
      final assetPath = address.substring(assetScheme.length);
      if (assetPath.isEmpty) {
        return _placeholder(context);
      }
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.asset(
          assetPath,
          height: height,
          width: width,
          fit: fit,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          errorBuilder: (context, error, stackTrace) => _placeholder(context),
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        address,
        height: height,
        width: width,
        fit: fit,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _skeleton(),
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      ),
    );
  }

  Widget _skeleton() => AppShimmer(
    child: AppShimmerBox(
      height: height ?? AppDimensions.iconXl,
      width: width,
      borderRadius: borderRadius,
    ),
  );

  Widget _placeholder(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: semanticLabel == null ? null : context.l10n.imageUnavailable,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: colors.surfaceGrey,
          borderRadius: borderRadius,
        ),
        child: Center(
          child: AppIcon(
            AppIcons.gallery,
            size: AppDimensions.iconMd,
            color: colors.textLightGrey,
          ),
        ),
      ),
    );
  }
}
