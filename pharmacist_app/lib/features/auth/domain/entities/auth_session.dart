/// The role a signed-in account holds, as `AccountType` in section 2.3 of the
/// API contract.
///
/// The numbers are the contract's, not ours, so they are written down rather
/// than left to declaration order.
enum AccountType {
  patient(1),
  pharmacy(2),
  warehouse(3),
  admin(4);

  const AccountType(this.wireValue);

  /// Returns the matching case, or null for a value this app does not know.
  ///
  /// Null rather than a throw or a fallback: a new account type added by the
  /// backend is not a parse error, and quietly treating it as `patient` would
  /// let the wrong person into the pharmacist app.
  static AccountType? fromWire(int value) {
    for (final type in values) {
      if (type.wireValue == value) {
        return type;
      }
    }
    return null;
  }

  final int wireValue;
}

/// The account behind a session.
class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.accountType,
    required this.isActive,
    this.email,
  });

  final String id;
  final String userName;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  /// Null only for accounts created before email became mandatory; see
  /// section 10, point 5 of the contract.
  final String? email;

  /// Null when the backend sent a value this app does not recognise.
  final AccountType? accountType;
  final bool isActive;

  String get displayName => '$firstName $lastName'.trim();
}

/// A signed-in session: the two tokens, when the short one dies, and who it
/// belongs to.
///
/// This is what `POST /api/auth/login` returns (section 3.1.4). It replaces
/// the earlier `LoginOutcome`, which modelled sign-in as returning an
/// approval status. The contract does not work that way: an account that is
/// not active is refused with 401 and no body to read a status from
/// (section 3.1.7).
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAtUtc,
    required this.user,
    this.permissions = const <String>[],
  });

  final String accessToken;
  final String refreshToken;
  final DateTime accessTokenExpiresAtUtc;
  final AuthenticatedUser user;

  /// Permission strings. The contract gives the shape but not the catalogue,
  /// so nothing branches on these yet.
  final List<String> permissions;

  /// Whether the access token is past its stated life.
  ///
  /// [now] is injectable so this is testable without waiting.
  bool isAccessTokenExpired({DateTime? now}) =>
      !(now ?? DateTime.now().toUtc()).isBefore(accessTokenExpiresAtUtc);
}
