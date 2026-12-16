import '../../../../core/network/upload/upload_file.dart';

/// Produces the licence file the pharmacist attaches.
///
/// A port rather than a call into a picker package, for two reasons. The
/// design draws the empty upload box and nothing else — there is no approved
/// sheet offering camera, gallery and files — so the real picker's interface
/// is still an open question. And the registration flow should not grow a
/// dependency on a plugin to be testable: a cubit test supplies a fake, and
/// the demo build supplies `DemoLicenceDocumentPicker`.
///
/// The real implementation reads the chosen file into memory and returns an
/// `UploadFile`; see that type for why this is bytes and not a path.
abstract interface class LicenceDocumentPicker {
  /// Returns the chosen file, or `null` when the pharmacist backed out.
  ///
  /// Throws nothing: a picker that could not open is a picker that returned
  /// nothing as far as the form is concerned.
  Future<UploadFile?> pick();
}
