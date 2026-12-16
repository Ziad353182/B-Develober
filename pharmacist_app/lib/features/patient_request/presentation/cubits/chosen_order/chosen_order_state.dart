import 'package:equatable/equatable.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/patient_request.dart';
import '../../../domain/patient_request_rules.dart';

/// States for the chosen-order screen with its chat thread. [actionFailure]
/// on the loaded state records a rejected advance or message send while the
/// order itself stays unchanged.
sealed class ChosenOrderState extends Equatable {
  const ChosenOrderState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ChosenOrderInitial extends ChosenOrderState {
  const ChosenOrderInitial();
}

final class ChosenOrderLoading extends ChosenOrderState {
  const ChosenOrderLoading(this.requestId);

  final String requestId;

  @override
  List<Object?> get props => <Object?>[requestId];
}

final class ChosenOrderLoaded extends ChosenOrderState {
  const ChosenOrderLoaded({
    required this.order,
    required this.messages,
    this.actionFailure,
  });

  final ChosenOrder order;
  final List<ChatMessage> messages;
  final Failure? actionFailure;

  bool get canRevealContact => PatientContactRule.canRevealContact(order);

  @override
  List<Object?> get props => <Object?>[order, messages, actionFailure];
}

final class ChosenOrderError extends ChosenOrderState {
  const ChosenOrderError({required this.failure, required this.requestId});

  final Failure failure;
  final String requestId;

  @override
  List<Object?> get props => <Object?>[failure, requestId];
}
