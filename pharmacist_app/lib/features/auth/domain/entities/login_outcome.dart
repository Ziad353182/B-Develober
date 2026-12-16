/// Where an account stands once the credentials themselves are accepted.
///
/// **Only states the approved design already draws a screen for exist here.**
/// A pharmacy that signs in has been through registration, so it is in one of
/// the three positions that flow defines: approved, still waiting for the
/// administration, or sent back with notes. The last two reuse the screens the
/// registration flow already has, because they are the same condition seen
/// through a different door.
///
/// Deliberately absent: `disabled`, `suspended`, `locked`, `deleted`. The task
/// raised an account being disabled as a possibility *if the business rules
/// support it*; no requirement or design states that they do, so inventing the
/// state — and the screen it would need — would be inventing a business rule.
/// It is listed as an open decision in `docs/authentication-feature.md`.
enum PharmacistAccountStatus {
  /// Approved. The pharmacist may use the application.
  active,

  /// Registered, and waiting for the administration to decide.
  pendingApproval,

  /// Sent back with notes. The same condition the rejected screen shows.
  notApproved,
}

/// What the backend answered when credentials were submitted.
///
/// Wrong credentials are **not** one of these: they are an
/// `UnauthorizedFailure`, because the request was refused rather than
/// answered. This type only describes an account the backend recognised.
class LoginOutcome {
  const LoginOutcome({required this.status, this.administrationNote});

  final PharmacistAccountStatus status;

  /// What the reviewer wrote, when the account was sent back. Written by the
  /// administration, so it is displayed as it arrives and never interpreted.
  final String? administrationNote;

  bool get isActive => status == PharmacistAccountStatus.active;

  bool get isPendingApproval =>
      status == PharmacistAccountStatus.pendingApproval;

  bool get isNotApproved => status == PharmacistAccountStatus.notApproved;
}
