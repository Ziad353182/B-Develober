import 'dart:typed_data';

import '../../../../core/network/upload/upload_file.dart';
import '../../domain/services/licence_document_picker.dart';

/// A stand-in for the file picker. **Nothing here reads a real file.**
///
/// The design draws the empty upload box and no picker, so the sheet that
/// would offer camera, gallery and files has not been approved and is not
/// built. This returns a small placeholder document so the attached state of
/// the field can be seen and the rest of the flow exercised.
///
/// The real implementation reads the chosen file into memory behind the same
/// interface; replacing it is one line in `registration_module.dart`.
class DemoLicenceDocumentPicker implements LicenceDocumentPicker {
  const DemoLicenceDocumentPicker({
    this.fileName = 'licence-demo.pdf',
    this.latency = const Duration(milliseconds: 400),
  });

  /// Shown on the field once "attached". Not localised: a file name is a file
  /// name in both languages, and this one says plainly that it is a stand-in.
  final String fileName;

  /// Stands in for the time a real picker takes to open and read a file.
  final Duration latency;

  @override
  Future<UploadFile?> pick() async {
    await Future<void>.delayed(latency);

    // A minimal, valid PDF header and trailer. Not a licence, and not read
    // from the device: enough bytes for the field to have something with a
    // size, and recognisable as fabricated if it ever reaches a log.
    final bytes = Uint8List.fromList(
      '%PDF-1.4\n% demo placeholder, not a real document\n%%EOF\n'.codeUnits,
    );

    return UploadFile(
      bytes: bytes,
      filename: fileName,
      contentType: 'application/pdf',
    );
  }
}
