import 'package:permission_handler/permission_handler.dart' as handler;

/// The device capabilities the app asks for.
enum AppPermission {
  /// Photographing a prescription or a licence.
  camera,

  /// Picking an existing photograph. On Android 13 and above this is the
  /// per-media permission, not the whole of external storage.
  photos,

  /// Showing nearby warehouses, and attaching a location to a delivery.
  location,

  /// Order and dispute notifications.
  notifications,
}

/// The states a permission can be in, as the app has to treat them.
enum PermissionStatus {
  /// Granted. Proceed.
  granted,

  /// Refused this time. Asking again is allowed, so the app may explain why it
  /// needs the permission and offer the prompt once more.
  denied,

  /// Refused permanently, or the platform will not show the prompt again.
  /// **Asking again does nothing** — the only route is the system settings
  /// page, so the app must say so instead of showing a button that appears to
  /// do nothing.
  permanentlyDenied,

  /// Blocked by a device policy or parental controls. The user cannot grant it
  /// themselves, so sending them to settings would be misleading.
  restricted;

  bool get isGranted => this == PermissionStatus.granted;

  /// Whether the prompt is worth showing again.
  bool get canAskAgain => this == PermissionStatus.denied;

  /// Whether the only remaining route is the settings page.
  bool get needsSettings => this == PermissionStatus.permanentlyDenied;
}

/// Requests and reports device permissions.
///
/// An interface, so a widget test can grant or refuse without a platform
/// channel, and so the one package this wraps stays replaceable.
///
/// **Permissions are requested in context, never at launch.** The prompt is
/// shown when the pharmacist taps "photograph the prescription", at the moment
/// the reason is obvious. A wall of prompts on first run gets refused, and a
/// refused camera permission on an app whose job is photographing
/// prescriptions is a support call.
abstract interface class PermissionService {
  /// The current state, without showing a prompt.
  Future<PermissionStatus> status(AppPermission permission);

  /// Shows the system prompt if it can, and reports the result.
  Future<PermissionStatus> request(AppPermission permission);

  /// Opens this app's page in the system settings.
  ///
  /// Only route for [PermissionStatus.permanentlyDenied]. Returns whether the
  /// settings page opened; the app cannot know what the user did there, so
  /// re-check the status when the app resumes.
  Future<bool> openSettings();
}

/// [PermissionService] backed by `permission_handler`.
class DevicePermissionService implements PermissionService {
  const DevicePermissionService();

  @override
  Future<PermissionStatus> status(AppPermission permission) async =>
      _translate(await _handlerFor(permission).status);

  @override
  Future<PermissionStatus> request(AppPermission permission) async =>
      _translate(await _handlerFor(permission).request());

  @override
  Future<bool> openSettings() => handler.openAppSettings();

  handler.Permission _handlerFor(AppPermission permission) =>
      switch (permission) {
        AppPermission.camera => handler.Permission.camera,
        AppPermission.photos => handler.Permission.photos,
        // Coarse location is enough to list nearby warehouses, and asking for
        // precise location the product does not need is a permission the
        // pharmacist is right to refuse.
        AppPermission.location => handler.Permission.locationWhenInUse,
        AppPermission.notifications => handler.Permission.notification,
      };

  /// Collapses the package's nine states onto the four the app acts on.
  PermissionStatus _translate(handler.PermissionStatus status) =>
      switch (status) {
        handler.PermissionStatus.granted ||
        // iOS grants photo access to a chosen subset; for the app's purpose —
        // the pharmacist picks one image — that is a grant.
        handler.PermissionStatus.limited ||
        handler.PermissionStatus.provisional => PermissionStatus.granted,
        handler.PermissionStatus.denied => PermissionStatus.denied,
        handler.PermissionStatus.permanentlyDenied =>
          PermissionStatus.permanentlyDenied,
        handler.PermissionStatus.restricted => PermissionStatus.restricted,
      };
}

/// Grants everything, for tests and for a screen built before the real flow.
class AlwaysGrantedPermissionService implements PermissionService {
  const AlwaysGrantedPermissionService();

  @override
  Future<PermissionStatus> status(AppPermission permission) async =>
      PermissionStatus.granted;

  @override
  Future<PermissionStatus> request(AppPermission permission) async =>
      PermissionStatus.granted;

  @override
  Future<bool> openSettings() async => false;
}
