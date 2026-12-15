import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/logging/app_logger.dart';
import '../../../domain/warehouse.dart';
import '../../../domain/warehouse_repository.dart';
import 'warehouse_details_state.dart';

export 'warehouse_details_state.dart';

class WarehouseDetailsCubit extends Cubit<WarehouseDetailsState> {
  WarehouseDetailsCubit(this._repository, {this._logger})
    : super(const WarehouseDetailsInitial());

  final WarehouseRepository _repository;
  final AppLogger? _logger;
  String? _warehouseId;
  WarehouseDetails? _lastDetails;
  String _lastQuery = '';
  List<WarehouseProduct> _lastVisibleProducts = const <WarehouseProduct>[];
  String _lastVisibleQuery = '';
  int _searchSequence = 0;

  Future<void> load(String warehouseId) async {
    _warehouseId = warehouseId;
    // A reload may target a different warehouse, so the previous
    // catalogue leaves now: a failed reload must never keep showing (or
    // searching) the old warehouse's products.
    _lastDetails = null;
    _lastVisibleProducts = const <WarehouseProduct>[];
    _lastVisibleQuery = '';
    _lastQuery = '';
    final sequence = ++_searchSequence;
    emit(WarehouseDetailsLoading(warehouseId));
    final result = await _repository.fetchWarehouseDetails(warehouseId);
    if (isClosed || sequence != _searchSequence) {
      return;
    }
    result.fold(
      onSuccess: (details) {
        _lastDetails = details;
        _lastVisibleProducts = details.products;
        _lastVisibleQuery = '';
        emit(
          WarehouseDetailsLoaded(
            details: details,
            visibleProducts: details.products,
            query: '',
          ),
        );
      },
      onFailure: (failure) {
        _logger?.warning(
          'warehouse details load failed (warehouse: $warehouseId)',
          error: failure,
        );
        emit(WarehouseDetailsError(failure: failure, warehouseId: warehouseId));
      },
    );
  }

  Future<void> search(String query) async {
    final warehouseId = _warehouseId;
    final details = _lastDetails;
    _lastQuery = query;
    if (warehouseId == null || details == null) {
      // Nothing loaded to search yet: say so in state instead of
      // silently dropping the query on the floor.
      emit(WarehouseDetailsSearchNotReady(query: query));
      return;
    }
    // No loading state per query: current results stay on screen while the
    // search runs, and a stale response must not overwrite a newer query.
    final sequence = ++_searchSequence;
    final result = await _repository.searchProducts(warehouseId, query);
    if (isClosed || sequence != _searchSequence) {
      return;
    }
    result.fold(
      onSuccess: (products) {
        _lastVisibleProducts = products;
        _lastVisibleQuery = query;
        if (products.isEmpty) {
          emit(WarehouseDetailsSearchEmpty(details: details, query: query));
        } else {
          emit(
            WarehouseDetailsLoaded(
              details: details,
              visibleProducts: products,
              query: query,
            ),
          );
        }
      },
      onFailure: (failure) {
        _logger?.warning(
          'warehouse product search failed (warehouse: $warehouseId)',
          error: failure,
        );
        // Details are loaded, so a failed search must not blank the
        // catalogue: keep the last results on screen, carry the failure
        // on the state, and let retry re-run this query.
        if (_lastVisibleProducts.isEmpty) {
          emit(
            WarehouseDetailsSearchEmpty(
              details: details,
              query: query,
              searchFailure: failure,
            ),
          );
        } else {
          emit(
            WarehouseDetailsLoaded(
              details: details,
              visibleProducts: _lastVisibleProducts,
              query: _lastVisibleQuery,
              searchFailure: failure,
            ),
          );
        }
      },
    );
  }

  Future<void> retry() async {
    final warehouseId = _warehouseId;
    if (warehouseId == null) {
      return;
    }
    if (_lastQuery.isNotEmpty && _lastDetails != null) {
      await search(_lastQuery);
    } else {
      await load(warehouseId);
    }
  }
}
