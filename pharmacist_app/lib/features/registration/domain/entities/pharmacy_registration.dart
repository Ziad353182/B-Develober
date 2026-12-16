import '../../../../core/network/upload/upload_file.dart';

/// Everything a pharmacist fills in on the registration form.
///
/// A value object, not a DTO: it carries what the person typed, in the shape
/// the application reasons about. **There is no `toJson` here on purpose.**
/// The backend contract for this submission does not exist yet, and a field
/// name written now would be a guess that the real data source has to unpick.
/// Mapping belongs to the data source that speaks to the real endpoint.
class PharmacyRegistration {
  const PharmacyRegistration({
    required this.pharmacyName,
    required this.pharmacistName,
    required this.phone,
    required this.licenceNumber,
    required this.password,
    required this.acceptedTerms,
    this.licenceDocument,
    this.location,
  });

  /// The pharmacy's name as printed on the licence.
  final String pharmacyName;

  /// The pharmacist accountable for the pharmacy.
  final String pharmacistName;

  /// The national mobile number, Western digits, no country code. See
  /// `Validators.phone`.
  final String phone;

  /// The practice licence number. **No format is documented**, so nothing in
  /// the app validates its shape beyond requiring a value.
  final String licenceNumber;

  /// Never logged, never written to storage by this layer, and held only
  /// until the submission completes.
  final String password;

  /// Whether the terms and the privacy policy were accepted.
  final bool acceptedTerms;

  /// A scan or photograph of the licence. Optional in this type because the
  /// design marks no field as required; whether the backend requires it is
  /// an open question.
  final UploadFile? licenceDocument;

  /// Where the pharmacy is. Optional for the same reason, and absent in this
  /// build because the map screen the design points at does not exist yet.
  final PharmacyLocation? location;

  bool get hasLicenceDocument => licenceDocument != null;
}

/// A point on the map, with whatever the picker could resolve as an address.
///
/// Declared so the form has somewhere to put a location once the map screen
/// exists. Nothing produces one yet.
class PharmacyLocation {
  const PharmacyLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final double latitude;
  final double longitude;

  /// A human readable address, when the picker could resolve one.
  final String? address;
}
