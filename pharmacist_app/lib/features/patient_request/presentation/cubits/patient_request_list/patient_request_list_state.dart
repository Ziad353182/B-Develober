import 'package:equatable/equatable.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/patient_request.dart';

/// States for the request list screen. The loaded state carries no countdown
/// values; the cubit computes them from its injected clock on demand.
sealed class PatientRequestListState extends Equatable {
  const PatientRequestListState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class PatientRequestListInitial extends PatientRequestListState {
  const PatientRequestListInitial();
}

final class PatientRequestListLoading extends PatientRequestListState {
  const PatientRequestListLoading(this.statusFilter);

  final RequestStatus? statusFilter;

  @override
  List<Object?> get props => <Object?>[statusFilter];
}

final class PatientRequestListLoaded extends PatientRequestListState {
  const PatientRequestListLoaded({
    required this.requests,
    required this.statusFilter,
    required this.now,
  });

  final List<PatientRequest> requests;
  final RequestStatus? statusFilter;

  /// Clock reading the countdowns were computed at. The cubit re-emits with
  /// a fresh value on every tick so remaining and expired labels refresh;
  /// an unchanged value compares equal and the emit is dropped.
  final DateTime now;

  @override
  List<Object?> get props => <Object?>[requests, statusFilter, now];
}

final class PatientRequestListEmpty extends PatientRequestListState {
  const PatientRequestListEmpty({required this.statusFilter});

  final RequestStatus? statusFilter;

  @override
  List<Object?> get props => <Object?>[statusFilter];
}

final class PatientRequestListError extends PatientRequestListState {
  const PatientRequestListError({
    required this.failure,
    required this.statusFilter,
  });

  final Failure failure;
  final RequestStatus? statusFilter;

  @override
  List<Object?> get props => <Object?>[failure, statusFilter];
}
