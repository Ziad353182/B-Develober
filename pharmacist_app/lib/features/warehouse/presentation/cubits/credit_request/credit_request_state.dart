import 'package:equatable/equatable.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/warehouse.dart';

/// States for the credit activation form. Editing, failure and blocked
/// states all carry the entered note so a retry never loses it.
sealed class CreditRequestState extends Equatable {
  const CreditRequestState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// While the warehouse summary loads. The form renders only once the cubit
/// holds the warehouse, so submit stays disabled until then.
final class CreditRequestLoadingDetails extends CreditRequestState {
  const CreditRequestLoadingDetails(this.warehouseId);

  final String warehouseId;

  @override
  List<Object?> get props => <Object?>[warehouseId];
}

/// The warehouse fetch failed before the form could render.
final class CreditRequestLoadError extends CreditRequestState {
  const CreditRequestLoadError({
    required this.failure,
    required this.warehouseId,
  });

  final Failure failure;
  final String warehouseId;

  @override
  List<Object?> get props => <Object?>[failure, warehouseId];
}

final class CreditRequestEditing extends CreditRequestState {
  const CreditRequestEditing({this.note = ''});

  final String note;

  @override
  List<Object?> get props => <Object?>[note];
}

final class CreditRequestSubmitting extends CreditRequestState {
  const CreditRequestSubmitting({required this.note});

  final String note;

  @override
  List<Object?> get props => <Object?>[note];
}

final class CreditRequestSuccess extends CreditRequestState {
  const CreditRequestSuccess(this.request);

  final CreditActivationRequest request;

  @override
  List<Object?> get props => <Object?>[request];
}

final class CreditRequestFailure extends CreditRequestState {
  const CreditRequestFailure({
    required this.note,
    required this.failure,
    required this.creditStatus,
  });

  final String note;
  final Failure failure;

  /// The status the failed send was attempted under, carried here so the
  /// retry never has to reach back into the cubit's loaded warehouse.
  final CreditStatus creditStatus;

  @override
  List<Object?> get props => <Object?>[note, failure, creditStatus];
}

/// Emitted when the credit rule blocks the submit before the repository is
/// ever called (credit already active or a request already pending).
final class CreditRequestBlocked extends CreditRequestState {
  const CreditRequestBlocked({required this.note, required this.creditStatus});

  final String note;
  final CreditStatus creditStatus;

  @override
  List<Object?> get props => <Object?>[note, creditStatus];
}
