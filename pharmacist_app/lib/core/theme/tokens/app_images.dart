/// Every bundled illustration, named for the state it shows.
///
/// The same rule as `AppIcons`: a screen names a role, never a path. When the
/// design replaces an illustration it is replaced here, not in each screen
/// that happens to draw it.
///
/// Icons live in `AppIcons` and are rendered by `AppIcon`. These are raster
/// and vector artwork that is not part of the icon vocabulary: an
/// illustration carries a scene, an icon carries a meaning.
abstract final class AppImages {
  static const String _base = 'assets/images';

  /// The designer's animated "document being reviewed" artwork, shown while a
  /// registration is awaiting the administration's decision. Exported from
  /// the design file as the animated GIF it was drawn as, rather than
  /// rebuilt: the motion is part of the approved design.
  static const String registrationUnderReview =
      '$_base/registration/review_pending.gif';

  /// The artwork for a registration the administration sent back.
  static const String registrationRejected =
      '$_base/registration/registration_rejected.png';

  /// The mint shape the design places behind a result illustration.
  static const String resultBlob = '$_base/registration/result_blob.svg';

  /// Everything declared above, for the test that checks each file is both on
  /// disk and declared to the bundler.
  static const List<String> all = <String>[
    registrationUnderReview,
    registrationRejected,
    resultBlob,
  ];
}
