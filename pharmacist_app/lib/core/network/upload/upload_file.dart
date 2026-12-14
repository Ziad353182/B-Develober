import 'dart:typed_data';

/// A file being uploaded, held as bytes.
///
/// **Bytes, not a path, and that is a requirement rather than a convenience.**
/// A prescription photographed in the app must never be written to disk: the
/// image is a patient's medical record, the gallery and the app's cache
/// directory are both readable by a backup, and a file deleted after upload is
/// still recoverable. Taking a path would mean the file already exists
/// somewhere. Taking bytes means the image lives in memory, goes to the
/// backend, and is gone when the screen is.
///
/// A licence or a stock sheet the pharmacist picks from their own files is a
/// different matter — that file is already on disk and was theirs to begin
/// with. Read it into bytes at the picker and pass it through the same type:
/// one upload path is easier to audit than two.
class UploadFile {
  const UploadFile({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });

  /// The contents. Never written anywhere by this layer.
  final Uint8List bytes;

  /// The name sent in the multipart part. Not a path: a path leaks where the
  /// file came from, which for a photo is the device's directory layout.
  final String filename;

  /// MIME type, `image/jpeg` or `application/pdf`.
  final String contentType;

  int get sizeInBytes => bytes.length;

  /// Size in whole megabytes, for a message to the user.
  double get sizeInMegabytes => bytes.length / (1024 * 1024);
}

/// The limits the app enforces before it starts an upload.
///
/// Client-side, so a pharmacist on a slow connection is told immediately
/// instead of after a two minute upload that the backend rejects. **The backend
/// enforces its own limits**, which are the ones that count; these only have to
/// be no larger.
abstract final class UploadLimits {
  /// Images are compressed to this before sending. Chosen so a prescription
  /// stays legible — a pharmacist has to read the dosage — while uploading in
  /// seconds on a mobile connection in a pharmacy with thick walls.
  static const int maxImageBytes = 1536 * 1024;

  /// Documents are not recompressed, so the ceiling is higher.
  static const int maxDocumentBytes = 10 * 1024 * 1024;

  /// The image formats the app sends. A photo is re-encoded to JPEG; a PNG is
  /// accepted because a screenshot of a sheet is a real case.
  static const Set<String> allowedImageTypes = <String>{
    'image/jpeg',
    'image/png',
  };

  static const Set<String> allowedDocumentTypes = <String>{
    'image/jpeg',
    'image/png',
    'application/pdf',
  };

  /// Whether [file] is within the image limit.
  static bool isImageWithinLimit(UploadFile file) =>
      file.sizeInBytes <= maxImageBytes;

  /// Whether [file] is within the document limit.
  static bool isDocumentWithinLimit(UploadFile file) =>
      file.sizeInBytes <= maxDocumentBytes;
}
