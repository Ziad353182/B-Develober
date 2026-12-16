import 'package:equatable/equatable.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/warehouse.dart';

/// States for the warehouse details screen. The search-empty state keeps the
/// loaded details so the warehouse header can stay visible above the empty
/// result message.
sealed class WarehouseDetailsState extends Equatable {
  const WarehouseDetailsState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class WarehouseDetailsInitial extends WarehouseDetailsState {
  const WarehouseDetailsInitial();
}

final class WarehouseDetailsLoading extends WarehouseDetailsState {
  const WarehouseDetailsLoading(this.warehouseId);

  final String warehouseId;

  @override
  List<Object?> get props => <Object?>[warehouseId];
}

final class WarehouseDetailsLoaded extends WarehouseDetailsState {
  const WarehouseDetailsLoaded({
    required this.details,
    required this.visibleProducts,
    required this.query,
    this.searchFailure,
  });

  final WarehouseDetails details;
  final List<WarehouseProduct> visibleProducts;
  final String query;

  /// Set when the latest search failed: the products above stay on screen
  /// and the page shows this failure as a banner instead of an error page.
  final Failure? searchFailure;

  @override
  List<Object?> get props => <Object?>[
    details,
    visibleProducts,
    query,
    searchFailure,
  ];
}

final class WarehouseDetailsSearchEmpty extends WarehouseDetailsState {
  const WarehouseDetailsSearchEmpty({
    required this.details,
    required this.query,
    this.searchFailure,
  });

  final WarehouseDetails details;
  final String query;

  /// Set when the latest search failed after an empty result was showing.
  final Failure? searchFailure;

  @override
  List<Object?> get props => <Object?>[details, query, searchFailure];
}

/// A search arrived before any details were loaded. Explicit instead of
/// a silent no-op, so the caller can tell the search went nowhere.
final class WarehouseDetailsSearchNotReady extends WarehouseDetailsState {
  const WarehouseDetailsSearchNotReady({required this.query});

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

final class WarehouseDetailsError extends WarehouseDetailsState {
  const WarehouseDetailsError({
    required this.failure,
    required this.warehouseId,
  });

  final Failure failure;
  final String warehouseId;

  @override
  List<Object?> get props => <Object?>[failure, warehouseId];
}
