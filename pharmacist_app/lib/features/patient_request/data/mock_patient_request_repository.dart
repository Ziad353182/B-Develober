import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../domain/patient_request.dart';
import '../domain/patient_request_repository.dart';
import '../domain/patient_request_rules.dart';

/// Deterministic in-memory repository with realistic Arabic sample data.
/// No randomness and no network: every timestamp derives from the injected
/// clock, which defaults to [seededNow].
final class MockPatientRequestRepository implements PatientRequestRepository {
  MockPatientRequestRepository({
    this.simulateFailure = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? _defaultClock {
    _requests = _seedRequests();
    _chosenOrders = _seedChosenOrders(_requests);
    _chat = _seedChat();
  }

  static DateTime _defaultClock() => seededNow;

  /// Fixed reference instant all seeded countdowns are relative to.
  static final DateTime seededNow = DateTime.utc(2026, 12, 14, 10);

  /// When true, every call returns an unexpected failure. Test seam for the
  /// cubit error states.
  final bool simulateFailure;
  final DateTime Function() _clock;

  late final List<PatientRequest> _requests;
  late final Map<String, ChosenOrder> _chosenOrders;
  late final Map<String, List<ChatMessage>> _chat;
  final List<PharmacistOffer> _sentOffers = <PharmacistOffer>[];
  int _sentChatCounter = 0;

  /// Offers accepted by [sendOffer], in call order.
  List<PharmacistOffer> get sentOffers =>
      List<PharmacistOffer>.unmodifiable(_sentOffers);

  Failure get _failure =>
      const Failure.unexpected(debugMessage: 'mock failure');

  Failure _notFound(String field) {
    return Failure.validation(
      fieldErrors: <String, List<String>>{
        field: const <String>['not_found'],
      },
    );
  }

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final result = status == null
        ? _requests
        : _requests.where((request) => request.status == status).toList();
    return Success(List<PatientRequest>.unmodifiable(result));
  }

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    for (final request in _requests) {
      if (request.id == requestId) {
        return Success(request);
      }
    }
    return FailureResult(_notFound('requestId'));
  }

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final violation = OfferPricingRule.violationForOffer(offer);
    if (violation != null) {
      return FailureResult(
        Failure.validation(
          fieldErrors: <String, List<String>>{
            'totalPrice': <String>[violation.name],
          },
        ),
      );
    }
    _sentOffers.add(offer);
    return Success(offer);
  }

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final order = _chosenOrders[requestId];
    if (order == null) {
      return FailureResult(_notFound('requestId'));
    }
    return Success(order);
  }

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final order = _chosenOrders[requestId];
    if (order == null) {
      return FailureResult(_notFound('requestId'));
    }
    if (!OrderProgressionRule.canAdvanceTo(
      from: order.currentStatus,
      to: nextStatus,
    )) {
      return const FailureResult(
        Failure.validation(
          fieldErrors: <String, List<String>>{
            'nextStatus': <String>['invalid_transition'],
          },
        ),
      );
    }
    final advanced = order.copyWith(
      timeline: <OrderTimelineEntry>[
        ...order.timeline,
        OrderTimelineEntry(status: nextStatus, at: _clock()),
      ],
    );
    _chosenOrders[requestId] = advanced;
    return Success(advanced);
  }

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final messages = _chat[requestId];
    if (messages == null) {
      return FailureResult(_notFound('requestId'));
    }
    return Success(List<ChatMessage>.unmodifiable(messages));
  }

  @override
  Future<Result<ChatMessage>> sendChatMessage(
    String requestId,
    String body,
  ) async {
    if (simulateFailure) {
      return FailureResult(_failure);
    }
    final messages = _chat[requestId];
    if (messages == null) {
      return FailureResult(_notFound('requestId'));
    }
    if (body.trim().isEmpty) {
      return const FailureResult(
        Failure.validation(
          fieldErrors: <String, List<String>>{
            'body': <String>['required'],
          },
        ),
      );
    }
    _sentChatCounter += 1;
    final message = ChatMessage(
      id: 'chat-sent-$_sentChatCounter',
      sender: ChatSender.pharmacist,
      body: body.trim(),
      sentAt: _clock(),
    );
    messages.add(message);
    return Success(message);
  }

  List<PatientRequest> _seedRequests() {
    final now = seededNow;
    return <PatientRequest>[
      PatientRequest(
        id: 'req-001',
        createdAt: now.subtract(const Duration(minutes: 28)),
        responseDeadline: now.add(const Duration(minutes: 42)),
        area: 'مدينة نصر',
        distanceKm: 1.8,
        prescriptionImageUrl:
            'https://example.invalid/prescriptions/req-001.jpg',
        patientNotes: 'المريض يحتاج الدواء اليوم قبل الساعة الثانية ظهرا',
        status: RequestStatus.newRequest,
      ),
      PatientRequest(
        id: 'req-002',
        createdAt: now.subtract(const Duration(minutes: 12)),
        responseDeadline: now.add(const Duration(minutes: 18)),
        area: 'المعادي',
        distanceKm: 3.4,
        prescriptionImageUrl:
            'https://example.invalid/prescriptions/req-002.jpg',
        patientNotes:
            'وصفة جديدة لدواء ضغط، ويفضل بديل بنفس المادة الفعالة لو غير متوفر',
        status: RequestStatus.newRequest,
      ),
      PatientRequest(
        id: 'req-003',
        createdAt: now.subtract(const Duration(minutes: 105)),
        responseDeadline: now.subtract(const Duration(minutes: 60)),
        area: 'مصر الجديدة',
        distanceKm: 5.1,
        patientNotes: 'طلب مكتمل وسلم للمريض',
        status: RequestStatus.delivered,
      ),
      PatientRequest(
        id: 'req-004',
        createdAt: now.subtract(const Duration(minutes: 55)),
        responseDeadline: now.subtract(const Duration(minutes: 10)),
        area: 'شبرا',
        distanceKm: 2.7,
        prescriptionImageUrl:
            'https://example.invalid/prescriptions/req-004.jpg',
        patientNotes: 'ألغى المريض الطلب لانتهاء الحاجة إليه',
        status: RequestStatus.cancelled,
      ),
    ];
  }

  Map<String, ChosenOrder> _seedChosenOrders(List<PatientRequest> requests) {
    final chosenRequest = requests
        .firstWhere((request) => request.id == 'req-001')
        .copyWith(status: RequestStatus.chosen);
    return <String, ChosenOrder>{
      'req-001': ChosenOrder(
        request: chosenRequest,
        patientName: 'أحمد محمود',
        patientPhone: '01001234567',
        patientAddress: 'شارع الطيران، مدينة نصر، القاهرة',
        latitude: 30.0611,
        longitude: 31.3265,
        timeline: <OrderTimelineEntry>[
          OrderTimelineEntry(
            status: RequestStatus.chosen,
            at: seededNow.subtract(const Duration(minutes: 3)),
          ),
        ],
      ),
    };
  }

  Map<String, List<ChatMessage>> _seedChat() {
    return <String, List<ChatMessage>>{
      'req-001': <ChatMessage>[
        ChatMessage(
          id: 'chat-001',
          sender: ChatSender.patient,
          body: 'مساء الخير، هل الدواء متوفر اليوم؟',
          sentAt: seededNow.subtract(const Duration(minutes: 2)),
        ),
        ChatMessage(
          id: 'chat-002',
          sender: ChatSender.pharmacist,
          body: 'مساء النور، نعم متوفر، جار تجهيزه لحضرتك',
          sentAt: seededNow.add(const Duration(minutes: 1)),
        ),
        ChatMessage(
          id: 'chat-003',
          sender: ChatSender.patient,
          body: 'تمام، في انتظار تأكيد التجهيز',
          sentAt: seededNow.add(const Duration(minutes: 3)),
        ),
      ],
      'req-002': <ChatMessage>[],
    };
  }
}
