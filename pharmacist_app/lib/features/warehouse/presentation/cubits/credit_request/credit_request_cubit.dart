import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/logging/app_logger.dart';
import '../../../domain/warehouse.dart';
import '../../../domain/warehouse_repository.dart';
import '../../../domain/warehouse_rules.dart';
import 'credit_request_state.dart';

export 'credit_request_state.dart';

class CreditRequestCubit extends Cubit<CreditRequestState> {
  CreditRequestCubit(this._repository, {this._logger})
    : super(const CreditRequestEditing());

  final WarehouseRepository _repository;
  final AppLogger? _logger;

  /// The warehouse under review, set by [load]. Page input data, not form
  /// state, so it lives outside the sealed states the form swaps between.
  Warehouse? warehouse;

  int _loadSequence = 0;

  Future<void> load(String warehouseId) async {
    final note = _currentNote();
    // A reload targets a warehouse that may differ from the loaded one,
    // so the previous warehouse leaves now: a failed reload must never
    // show (or submit under) the old warehouse's summary.
    warehouse = null;
    final sequence = ++_loadSequence;
    emit(CreditRequestLoadingDetails(warehouseId));
    final result = await _repository.fetchWarehouseDetails(warehouseId);
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    result.fold(
      onSuccess: (details) {
        warehouse = details.warehouse;
        emit(CreditRequestEditing(note: note));
      },
      onFailure: (failure) {
        _logger?.warning(
          'credit warehouse load failed (warehouse: $warehouseId)',
          error: failure,
        );
        emit(
          CreditRequestLoadError(failure: failure, warehouseId: warehouseId),
        );
      },
    );
  }

  String _currentNote() {
    return switch (state) {
      CreditRequestEditing(:final note) => note,
      CreditRequestSubmitting(:final note) => note,
      CreditRequestFailure(:final note) => note,
      CreditRequestBlocked(:final note) => note,
      CreditRequestSuccess(:final request) => request.note ?? '',
      CreditRequestLoadingDetails() || CreditRequestLoadError() => '',
    };
  }

  void setNote(String note) {
    // Only the editing and failure forms own an editable note. Blocked,
    // submitting, success, loading and load-error states keep their
    // verdict instead of silently collapsing back into editing.
    if (state is! CreditRequestEditing && state is! CreditRequestFailure) {
      return;
    }
    emit(CreditRequestEditing(note: note));
  }

  Future<void> submit({
    required String warehouseId,
    required CreditStatus creditStatus,
  }) async {
    // A second tap while a send is running would file a duplicate request;
    // the button loading state only hides the tap, this refuses it.
    if (state is CreditRequestSubmitting) {
      return;
    }
    final note = _currentNote();
    if (CreditRequestRule.isBlocked(creditStatus)) {
      _logger?.info(
        'credit request blocked by rule (warehouse: $warehouseId, '
        'status: ${creditStatus.name})',
      );
      emit(CreditRequestBlocked(note: note, creditStatus: creditStatus));
      return;
    }
    emit(CreditRequestSubmitting(note: note));
    final result = await _repository.sendCreditActivationRequest(
      CreditActivationRequest(
        warehouseId: warehouseId,
        note: note.trim().isEmpty ? null : note.trim(),
      ),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      onSuccess: (request) {
        _logger?.info('credit request sent (warehouse: $warehouseId)');
        emit(CreditRequestSuccess(request));
      },
      onFailure: (failure) {
        _logger?.warning(
          'credit request send failed (warehouse: $warehouseId)',
          error: failure,
        );
        emit(
          CreditRequestFailure(
            note: note,
            failure: failure,
            creditStatus: creditStatus,
          ),
        );
      },
    );
  }

  Future<void> retry({
    required String warehouseId,
    required CreditStatus creditStatus,
  }) {
    return submit(warehouseId: warehouseId, creditStatus: creditStatus);
  }
}
