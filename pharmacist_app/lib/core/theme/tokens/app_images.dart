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

  /// The artwork for a registration the administration sent back, animated to
  /// the same 1920 ms loop as [registrationUnderReview] so the two result
  /// screens read as one set.
  static const String registrationRejected =
      '$_base/registration/registration_rejected.gif';

  /// Resting frames of the two animated illustrations above.
  ///
  /// A GIF plays whatever the platform's reduce-motion setting says, so a
  /// screen that honours that setting needs a still to show instead. These are
  /// frame 0 of each clip, which is its resting pose.
  static const String registrationUnderReviewStill =
      '$_base/registration/review_pending_still.png';

  /// The designer's original flat export, which is the rejected clip's own
  /// resting pose — the GIF was built from it.
  static const String registrationRejectedStill =
      '$_base/registration/registration_rejected.png';

  /// The signed-in artwork.
  ///
  /// Built from the designer's own parts rather than drawn fresh: the scene,
  /// documents and magnifier are frame 0 of [registrationUnderReview], the
  /// check in the lens is drawn to the same proportions the rejected
  /// artwork's cross has (box and stroke as fractions of the lens radius),
  /// and the accent strokes are that artwork's own pair recoloured to
  /// `AppColors.statusSuccessBase`. Same 1920 ms loop as the other two.
  /// The shared authentication scene: the designer's documents and
  /// magnifier, with the lens left empty.
  ///
  /// Still artwork on purpose. The motion is drawn over it by `AppResultArt`
  /// at the display's own refresh rate, which the baked GIFs could not do —
  /// they ran at about four frames a second.
  static const String authScene = '$_base/auth/auth_scene.png';

  static const String loginSuccess = '$_base/auth/login_success.gif';

  static const String loginSuccessStill = '$_base/auth/login_success_still.png';

  /// The mint shape the design places behind a result illustration.
  static const String resultBlob = '$_base/registration/result_blob.svg';

  /// Shown when the inbox loaded and has nothing in it.
  static const String notificationsEmpty =
      'assets/illustrations/notifications_empty.svg';

  /// Shown when the credit activation request was sent.
  static const String creditRequestSuccess =
      'assets/illustrations/credit_request_success.png';

  /// Shown when sending the credit activation request failed.
  static const String creditRequestFailure =
      'assets/illustrations/credit_request_failure.png';

  /// Shown when the pharmacist's reply offer was sent.
  static const String sendOfferSuccess =
      'assets/illustrations/send_offer_success.svg';

  /// Shown when sending the pharmacist's reply offer failed.
  static const String sendOfferFailure =
      'assets/illustrations/send_offer_failure.svg';

  /// Everything declared above, for the test that checks each file is both on
  /// disk and declared to the bundler.
  static const List<String> all = <String>[
    registrationUnderReview,
    registrationUnderReviewStill,
    registrationRejected,
    registrationRejectedStill,
    authScene,
    loginSuccess,
    loginSuccessStill,
    resultBlob,
    notificationsEmpty,
    creditRequestSuccess,
    creditRequestFailure,
    sendOfferSuccess,
    sendOfferFailure,
  ];
}
