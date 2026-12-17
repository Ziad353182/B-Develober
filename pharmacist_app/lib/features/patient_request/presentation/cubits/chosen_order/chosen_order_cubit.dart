import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/logging/app_logger.dart';
import '../../../domain/patient_request.dart';
import '../../../domain/patient_request_repository.dart';
import '../../../domain/patient_request_rules.dart';
import 'chosen_order_state.dart';

export 'chosen_order_state.dart';

class ChosenOrderCubit extends Cubit<ChosenOrderState> {
  ChosenOrderCubit(this._repository, {this._logger})
    : super(const ChosenOrderInitial());

  final PatientRequestRepository _repository;
  final AppLogger? _logger;
  String? _requestId;

  // Advance and chat send share one in-flight slot: a second call while one
  // is running is ignored instead of racing the same loaded state.
  bool _actionInFlight = false;
  int _loadSequence = 0;

  Future<void> load(String requestId) async {
    // A slower earlier load must not overwrite a newer one's result.
    final sequence = ++_loadSequence;
    _requestId = requestId;
    emit(ChosenOrderLoading(requestId));
    final orderResult = await _repository.fetchChosenOrder(requestId);
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    final order = orderResult.fold<ChosenOrder?>(
      onSuccess: (value) => value,
      onFailure: (failure) {
        _logger?.warning(
          'chosen order load failed (request: $requestId)',
          error: failure,
        );
        emit(ChosenOrderError(failure: failure, requestId: requestId));
        return null;
      },
    );
    if (order == null) {
      return;
    }
    final chatResult = await _repository.fetchChatMessages(requestId);
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    final messages = chatResult.fold<List<ChatMessage>?>(
      onSuccess: (value) => value,
      onFailure: (failure) {
        _logger?.warning(
          'chosen order chat load failed (request: $requestId)',
          error: failure,
        );
        emit(ChosenOrderError(failure: failure, requestId: requestId));
        return null;
      },
    );
    if (messages == null) {
      return;
    }
    emit(ChosenOrderLoaded(order: order, messages: messages));
  }

  Future<void> retry() async {
    final requestId = _requestId;
    if (requestId != null) {
      await load(requestId);
    }
  }

  Future<void> advanceStatus() async {
    final current = state;
    if (current is! ChosenOrderLoaded) {
      return;
    }
    _clearActionFailure(current);
    final next = OrderProgressionRule.nextStatus(current.order.currentStatus);
    if (next == null) {
      _logger?.warning(
        'order advance refused at terminal status '
        '(request: $_requestId, status: ${current.order.currentStatus.name})',
      );
      emit(
        ChosenOrderLoaded(
          order: current.order,
          messages: current.messages,
          actionFailure: const Failure.validation(
            fieldErrors: <String, List<String>>{
              'nextStatus': <String>['invalid_transition'],
            },
          ),
        ),
      );
      return;
    }
    await advanceTo(next);
  }

  Future<void> advanceTo(RequestStatus target) async {
    if (_actionInFlight) {
      return;
    }
    final current = state;
    final requestId = _requestId;
    if (current is! ChosenOrderLoaded || requestId == null) {
      return;
    }
    _clearActionFailure(current);
    // Refused here, before any repository call: the cubit is the only
    // caller path the page has, so the one-step rule cannot depend on
    // whichever repository implementation is registered.
    if (!OrderProgressionRule.canAdvanceTo(
      from: current.order.currentStatus,
      to: target,
    )) {
      _logger?.warning(
        'order advance refused by progression rule '
        '(request: $requestId, from: ${current.order.currentStatus.name}, '
        'to: ${target.name})',
      );
      emit(
        ChosenOrderLoaded(
          order: current.order,
          messages: current.messages,
          actionFailure: const Failure.validation(
            fieldErrors: <String, List<String>>{
              'nextStatus': <String>['invalid_transition'],
            },
          ),
        ),
      );
      return;
    }
    _actionInFlight = true;
    try {
      final result = await _repository.advanceOrderStatus(requestId, target);
      if (isClosed) {
        return;
      }
      result.fold(
        onSuccess: (order) {
          _logger?.info(
            'order advanced (request: $requestId, '
            'status: ${order.currentStatus.name})',
          );
          emit(ChosenOrderLoaded(order: order, messages: current.messages));
        },
        onFailure: (failure) {
          _logger?.warning(
            'order advance failed (request: $requestId, '
            'target: ${target.name})',
            error: failure,
          );
          emit(
            ChosenOrderLoaded(
              order: current.order,
              messages: current.messages,
              actionFailure: failure,
            ),
          );
        },
      );
    } finally {
      _actionInFlight = false;
    }
  }

  // True only when the message was sent. The chat sheet clears its input
  // only then, so a failed send never loses what was typed.
  Future<bool> sendMessage(String body) async {
    if (_actionInFlight) {
      return false;
    }
    final current = state;
    final requestId = _requestId;
    if (current is! ChosenOrderLoaded || requestId == null) {
      return false;
    }
    _clearActionFailure(current);
    _actionInFlight = true;
    try {
      final result = await _repository.sendChatMessage(requestId, body.trim());
      if (isClosed) {
        return false;
      }
      var sent = false;
      result.fold(
        onSuccess: (message) {
          sent = true;
          _logger?.info('chat message sent (request: $requestId)');
          emit(
            ChosenOrderLoaded(
              order: current.order,
              messages: <ChatMessage>[...current.messages, message],
            ),
          );
        },
        onFailure: (failure) {
          _logger?.warning(
            'chat send failed (request: $requestId)',
            error: failure,
          );
          emit(
            ChosenOrderLoaded(
              order: current.order,
              messages: current.messages,
              actionFailure: failure,
            ),
          );
        },
      );
      return sent;
    } finally {
      _actionInFlight = false;
    }
  }

  /// Drops the previous action's failure before a new attempt, so a repeated
  /// identical failure is a state change the page can announce again.
  void _clearActionFailure(ChosenOrderLoaded current) {
    if (current.actionFailure == null) {
      return;
    }
    emit(ChosenOrderLoaded(order: current.order, messages: current.messages));
  }
}
