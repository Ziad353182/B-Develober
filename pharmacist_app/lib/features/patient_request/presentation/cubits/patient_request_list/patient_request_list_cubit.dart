import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/logging/app_logger.dart';
import '../../../domain/patient_request.dart';
import '../../../domain/patient_request_repository.dart';
import '../../../domain/patient_request_rules.dart';
import 'patient_request_list_state.dart';

export 'patient_request_list_state.dart';

class PatientRequestListCubit extends Cubit<PatientRequestListState> {
  PatientRequestListCubit(
    this._repository, {
    DateTime Function()? clock,
    this._logger,
    Duration tickInterval = const Duration(seconds: 1),
  }) : _clock = clock ?? DateTime.now,
       super(const PatientRequestListInitial()) {
    _ticker = Timer.periodic(tickInterval, (_) => tick());
  }

  final PatientRequestRepository _repository;
  final DateTime Function() _clock;
  final AppLogger? _logger;
  RequestStatus? _lastStatusFilter;
  Timer? _ticker;
  int _loadSequence = 0;

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }

  /// Re-emits the loaded state at the current clock reading so countdown
  /// and expiry labels recompute. The periodic timer calls this; tests
  /// call it directly after advancing a fake clock.
  void tick() {
    final current = state;
    if (current is PatientRequestListLoaded) {
      emit(
        PatientRequestListLoaded(
          requests: current.requests,
          statusFilter: current.statusFilter,
          now: _clock(),
        ),
      );
    }
  }

  Future<void> load({RequestStatus? status}) async {
    _lastStatusFilter = status;
    // A slower earlier load must not overwrite a newer filter's result.
    final sequence = ++_loadSequence;
    emit(PatientRequestListLoading(status));
    final result = await _repository.fetchRequests(status: status);
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    result.fold(
      onSuccess: (requests) {
        if (requests.isEmpty) {
          emit(PatientRequestListEmpty(statusFilter: status));
        } else {
          emit(
            PatientRequestListLoaded(
              requests: requests,
              statusFilter: status,
              now: _clock(),
            ),
          );
        }
      },
      onFailure: (failure) {
        _logger?.warning(
          'request list load failed (filter: ${status?.name ?? 'all'})',
          error: failure,
        );
        emit(PatientRequestListError(failure: failure, statusFilter: status));
      },
    );
  }

  Future<void> filterByStatus(RequestStatus? status) {
    return load(status: status);
  }

  Future<void> retry() {
    return load(status: _lastStatusFilter);
  }

  Duration remainingFor(PatientRequest request) {
    return ResponseCountdown.remainingForRequest(request, _clock());
  }

  /// How long ago the request arrived, on the card's clock.
  Duration sinceCreated(PatientRequest request) =>
      _clock().difference(request.createdAt);

  bool hasExpired(PatientRequest request) {
    return ResponseCountdown.hasExpired(request, _clock());
  }
}
