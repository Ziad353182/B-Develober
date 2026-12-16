import 'package:equatable/equatable.dart';

/// Lifecycle of a patient request and of the order created from it.
enum RequestStatus {
  newRequest,
  delivered,
  cancelled,
  chosen,
  preparing,
  readyForPickup,
}

/// How much of a request a pharmacy can supply right now.
enum Availability { full, partial, unavailable }

/// Who wrote a chat message.
enum ChatSender { pharmacist, patient }

/// One prescription request sent by a patient to nearby pharmacies.
final class PatientRequest extends Equatable {
  const PatientRequest({
    required this.id,
    required this.createdAt,
    required this.responseDeadline,
    required this.area,
    required this.distanceKm,
    this.prescriptionImageUrl,
    this.patientNotes = '',
    required this.status,
  });

  final String id;
  final DateTime createdAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    createdAt,
    responseDeadline,
    area,
    distanceKm,
    prescriptionImageUrl,
    patientNotes,
    status,
  ];

  /// Last moment the pharmacy may respond before the request expires.
  final DateTime responseDeadline;
  final String area;
  final double distanceKm;
  final String? prescriptionImageUrl;
  final String patientNotes;
  final RequestStatus status;

  PatientRequest copyWith({RequestStatus? status}) {
    return PatientRequest(
      id: id,
      createdAt: createdAt,
      responseDeadline: responseDeadline,
      area: area,
      distanceKm: distanceKm,
      prescriptionImageUrl: prescriptionImageUrl,
      patientNotes: patientNotes,
      status: status ?? this.status,
    );
  }
}

/// The pharmacy reply to one request. [totalPrice] stays null unless the
/// pricing rule allows showing one (see patient_request_rules.dart).
final class PharmacistOffer extends Equatable {
  const PharmacistOffer({
    required this.requestId,
    required this.availability,
    this.totalPrice,
    this.note,
  });

  final String requestId;
  final Availability availability;
  final double? totalPrice;
  final String? note;

  @override
  List<Object?> get props => <Object?>[
    requestId,
    availability,
    totalPrice,
    note,
  ];
}

/// One stamped step in a chosen order timeline.
final class OrderTimelineEntry extends Equatable {
  const OrderTimelineEntry({required this.status, required this.at});

  @override
  List<Object?> get props => <Object?>[status, at];

  final RequestStatus status;
  final DateTime at;
}

/// The order created when a patient chooses this pharmacy. Patient contact
/// fields live here only; they are revealed by PatientContactRule after the
/// chosen entry exists.
final class ChosenOrder extends Equatable {
  const ChosenOrder({
    required this.request,
    required this.patientName,
    required this.patientPhone,
    required this.patientAddress,
    required this.latitude,
    required this.longitude,
    required this.timeline,
  });

  final PatientRequest request;
  final String patientName;
  final String patientPhone;
  final String patientAddress;
  final double latitude;
  final double longitude;
  final List<OrderTimelineEntry> timeline;

  @override
  List<Object?> get props => <Object?>[
    request,
    patientName,
    patientPhone,
    patientAddress,
    latitude,
    longitude,
    timeline,
  ];

  /// Status of the most recent timeline entry, falling back to the request
  /// status while the timeline is still empty.
  RequestStatus get currentStatus =>
      timeline.isEmpty ? request.status : timeline.last.status;

  ChosenOrder copyWith({
    PatientRequest? request,
    List<OrderTimelineEntry>? timeline,
  }) {
    return ChosenOrder(
      request: request ?? this.request,
      patientName: patientName,
      patientPhone: patientPhone,
      patientAddress: patientAddress,
      latitude: latitude,
      longitude: longitude,
      timeline: timeline ?? this.timeline,
    );
  }
}

/// One message in the patient and pharmacy chat thread.
final class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final ChatSender sender;
  final String body;
  final DateTime sentAt;

  @override
  List<Object?> get props => <Object?>[id, sender, body, sentAt];
}
