/// Where a submitted registration stands.
///
/// Only the two states the design draws exist here. An approved pharmacy is
/// not one of them: approval sends the pharmacist to the application itself,
/// which is a different screen in a feature that has not been built.
enum RegistrationStatus {
  /// Received, and waiting for the administration to decide.
  underReview,

  /// Sent back with notes. The pharmacist corrects the details and submits
  /// again.
  rejected,
}

/// What the backend answered when a registration was submitted.
class RegistrationOutcome {
  const RegistrationOutcome({
    required this.status,
    this.reference,
    this.administrationNote,
  });

  final RegistrationStatus status;

  /// An identifier for the submission, when the backend returns one. Shown to
  /// nobody yet — the design puts no reference on either result screen — but
  /// carried so support can be given one later without a change of shape.
  final String? reference;

  /// What the reviewer wrote when they sent the registration back. Written by
  /// the administration, so it is displayed as it arrives and never
  /// interpreted.
  final String? administrationNote;

  bool get isUnderReview => status == RegistrationStatus.underReview;

  bool get isRejected => status == RegistrationStatus.rejected;
}
