import '../../../../core/result/result.dart';
import 'patient_request.dart';

/// Contract the presentation layer uses for Section 4. Implementations return
/// core [Result] values and never throw for expected failures.
abstract interface class PatientRequestRepository {
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status});

  Future<Result<PatientRequest>> fetchRequestDetails(String requestId);

  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer);

  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId);

  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  );

  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId);

  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body);
}
