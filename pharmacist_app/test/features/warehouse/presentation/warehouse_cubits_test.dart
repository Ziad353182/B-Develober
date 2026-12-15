import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/cubits/credit_request/credit_request_cubit.dart';
import 'package:pharmacist_app/features/warehouse/presentation/cubits/warehouse_details/warehouse_details_cubit.dart';

/// Records log lines so tests can prove failures are logged and safe.
final class _RecordingLogger implements AppLogger {
  final List<String> warnings = <String>[];
  final List<String> infos = <String>[];

  @override
  void debug(String message, {Object? context}) {}

  @override
  void info(String message, {Object? context}) => infos.add(message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      warnings.add(message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

/// Delegates to the seeded mock but holds credit sends and the first
/// search behind gates the test releases, so concurrent calls are
/// observable.
final class _GatedWarehouseRepository implements WarehouseRepository {
  _GatedWarehouseRepository(this._delegate);

  final WarehouseRepository _delegate;
  final Completer<void> _creditGate = Completer<void>();
  final Completer<void> _firstSearchGate = Completer<void>();
  int _searchCount = 0;

  int creditCallCount = 0;

  void releaseCredit() => _creditGate.complete();
  void releaseStaleSearch() => _firstSearchGate.complete();

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async {
    creditCallCount += 1;
    await _creditGate.future;
    return _delegate.sendCreditActivationRequest(request);
  }

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId) =>
      _delegate.fetchWarehouseDetails(warehouseId);

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async {
    _searchCount += 1;
    if (_searchCount == 1) {
      await _firstSearchGate.future;
    }
    return _delegate.searchProducts(warehouseId, query);
  }
}

/// Delegates to the seeded mock but holds the first details fetch behind a
/// gate the test releases, so an out-of-order load can be observed.
final class _GatedFetchRepository implements WarehouseRepository {
  _GatedFetchRepository(this._delegate);

  final WarehouseRepository _delegate;
  final Completer<void> _firstFetchGate = Completer<void>();
  int _fetchCount = 0;

  void releaseStaleFetch() => _firstFetchGate.complete();

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    _fetchCount += 1;
    if (_fetchCount == 1) {
      await _firstFetchGate.future;
    }
    return _delegate.fetchWarehouseDetails(warehouseId);
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) => _delegate.searchProducts(warehouseId, query);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => _delegate.sendCreditActivationRequest(request);
}

/// Delegates to the seeded mock but fails the first searches, so a search
/// failure after a successful load can be observed.
final class _FailingSearchRepository implements WarehouseRepository {
  _FailingSearchRepository(this._delegate, {this.failuresBeforeSuccess = 0});

  final WarehouseRepository _delegate;
  int failuresBeforeSuccess;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId) =>
      _delegate.fetchWarehouseDetails(warehouseId);

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async {
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess -= 1;
      return const FailureResult(
        Failure.unexpected(debugMessage: 'search failed'),
      );
    }
    return _delegate.searchProducts(warehouseId, query);
  }

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => _delegate.sendCreditActivationRequest(request);
}

void main() {
  group('WarehouseDetailsCubit', () {
    test('load emits loading then loaded with all products', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Object>[
          isA<WarehouseDetailsLoading>(),
          isA<WarehouseDetailsLoaded>(),
        ]),
      );
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);
      await expectation;

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.details.warehouse.creditStatus, CreditStatus.notActivated);
      expect(state.visibleProducts, hasLength(9));
      expect(state.query, '');
    });

    test('search before any load emits the not-ready state', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);

      await cubit.search('بارا');

      final state = cubit.state as WarehouseDetailsSearchNotReady;
      expect(state.query, 'بارا');
    });

    test('a failed reload clears the previous warehouse details', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);
      expect(cubit.state, isA<WarehouseDetailsLoaded>());

      await cubit.load('wh-missing');

      expect(cubit.state, isA<WarehouseDetailsError>());
      await cubit.search('بارا');
      expect(cubit.state, isA<WarehouseDetailsSearchNotReady>());
    });

    test('search narrows visible products by name', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      await cubit.search('بارا');

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.visibleProducts.single.id, 'prod-001');
      expect(state.query, 'بارا');
      expect(
        state.details.warehouse.id,
        MockWarehouseRepository.primaryWarehouseId,
      );
    });

    test('search matches the active ingredient', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      await cubit.search('بانثينول');

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.visibleProducts.single.id, 'prod-007');
    });

    test('search with no match emits the empty search state', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      await cubit.search('غير موجود نهائيا');

      final state = cubit.state as WarehouseDetailsSearchEmpty;
      expect(state.query, 'غير موجود نهائيا');
      expect(
        state.details.warehouse.id,
        MockWarehouseRepository.primaryWarehouseId,
      );
    });

    test('clearing the search restores every product', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);
      await cubit.search('بارا');

      await cubit.search('');

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.visibleProducts, hasLength(9));
      expect(state.query, '');
    });

    test('load failure emits the error state with the warehouse id', () async {
      final cubit = WarehouseDetailsCubit(
        MockWarehouseRepository(simulateFailure: true),
      );
      addTearDown(cubit.close);

      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      final state = cubit.state as WarehouseDetailsError;
      expect(state.failure, isA<UnexpectedFailure>());
      expect(state.warehouseId, MockWarehouseRepository.primaryWarehouseId);
    });

    test('search emits no loading state while it runs', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      final seen = <WarehouseDetailsState>[];
      final subscription = cubit.stream.listen(seen.add);
      addTearDown(subscription.cancel);

      await cubit.search('بارا');
      await Future<void>.delayed(Duration.zero);

      expect(seen.whereType<WarehouseDetailsLoading>(), isEmpty);
      expect(cubit.state, isA<WarehouseDetailsLoaded>());
    });

    test(
      'a stale search finishing last does not overwrite the newer one',
      () async {
        final repository = _GatedWarehouseRepository(MockWarehouseRepository());
        final cubit = WarehouseDetailsCubit(repository);
        addTearDown(cubit.close);
        await cubit.load(MockWarehouseRepository.primaryWarehouseId);

        final stale = cubit.search('بارا');
        final fresh = cubit.search('');
        await fresh;
        repository.releaseStaleSearch();
        await stale;

        final state = cubit.state as WarehouseDetailsLoaded;
        expect(state.query, '');
        expect(state.visibleProducts, hasLength(9));
      },
    );

    test(
      'a stale load finishing last does not overwrite the newer load',
      () async {
        final repository = _GatedFetchRepository(MockWarehouseRepository());
        final cubit = WarehouseDetailsCubit(repository);
        addTearDown(cubit.close);

        final stale = cubit.load(MockWarehouseRepository.primaryWarehouseId);
        final fresh = cubit.load(MockWarehouseRepository.activeWarehouseId);
        await fresh;
        repository.releaseStaleFetch();
        await stale;

        final state = cubit.state as WarehouseDetailsLoaded;
        expect(
          state.details.warehouse.id,
          MockWarehouseRepository.activeWarehouseId,
        );
        expect(state.visibleProducts, hasLength(2));
      },
    );

    test('retry repeats the last search query', () async {
      final cubit = WarehouseDetailsCubit(MockWarehouseRepository());
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);
      await cubit.search('أوميبرازول');

      await cubit.retry();

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.query, 'أوميبرازول');
      expect(state.visibleProducts.single.id, 'prod-002');
    });

    test('a failed search keeps the loaded products and records '
        'the failure', () async {
      final cubit = WarehouseDetailsCubit(
        _FailingSearchRepository(
          MockWarehouseRepository(),
          failuresBeforeSuccess: 1,
        ),
      );
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      await cubit.search('بارا');

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.searchFailure, isA<UnexpectedFailure>());
      expect(state.visibleProducts, hasLength(9));
      expect(
        state.details.warehouse.id,
        MockWarehouseRepository.primaryWarehouseId,
      );
    });

    test('retry after a failed search re-runs the failed query', () async {
      final cubit = WarehouseDetailsCubit(
        _FailingSearchRepository(
          MockWarehouseRepository(),
          failuresBeforeSuccess: 1,
        ),
      );
      addTearDown(cubit.close);
      await cubit.load(MockWarehouseRepository.primaryWarehouseId);
      await cubit.search('بارا');

      await cubit.retry();

      final state = cubit.state as WarehouseDetailsLoaded;
      expect(state.searchFailure, isNull);
      expect(state.query, 'بارا');
      expect(state.visibleProducts.single.id, 'prod-001');
    });
  });

  group('CreditRequestCubit', () {
    test(
      'a stale load finishing last does not overwrite the newer load',
      () async {
        final repository = _GatedFetchRepository(MockWarehouseRepository());
        final cubit = CreditRequestCubit(repository);
        addTearDown(cubit.close);

        final stale = cubit.load(MockWarehouseRepository.primaryWarehouseId);
        await cubit.load(MockWarehouseRepository.activeWarehouseId);
        repository.releaseStaleFetch();
        await stale;

        expect(cubit.warehouse?.id, MockWarehouseRepository.activeWarehouseId);
        expect(cubit.state, isA<CreditRequestEditing>());
      },
    );

    test('submit succeeds when credit is not activated', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      cubit.setNote('نرغب في تفعيل شروط الائتمان');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      final state = cubit.state as CreditRequestSuccess;
      expect(
        state.request.warehouseId,
        MockWarehouseRepository.primaryWarehouseId,
      );
      expect(state.request.note, 'نرغب في تفعيل شروط الائتمان');
      expect(repository.creditRequestCallCount, 1);
    });

    test('submit stores the credit note trimmed', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      cubit.setNote('  نرغب في تفعيل شروط الائتمان  ');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      final state = cubit.state as CreditRequestSuccess;
      expect(state.request.note, 'نرغب في تفعيل شروط الائتمان');
    });

    test('submit succeeds again after a rejection', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      cubit.setNote('إعادة تقديم بعد استكمال الأوراق');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.rejectedWarehouseId,
        creditStatus: CreditStatus.rejected,
      );

      expect(cubit.state, isA<CreditRequestSuccess>());
      expect(repository.creditRequestCallCount, 1);
    });

    test('submit is blocked when credit is already active', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      cubit.setNote('طلب تجريبي');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.activeWarehouseId,
        creditStatus: CreditStatus.active,
      );

      final state = cubit.state as CreditRequestBlocked;
      expect(state.creditStatus, CreditStatus.active);
      expect(state.note, 'طلب تجريبي');
      expect(repository.creditRequestCallCount, 0);
    });

    test('submit is blocked while a request is pending', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.requested,
      );

      final state = cubit.state as CreditRequestBlocked;
      expect(state.creditStatus, CreditStatus.requested);
      expect(repository.creditRequestCallCount, 0);
    });

    test('repository failure keeps the note and retry keeps it too', () async {
      final cubit = CreditRequestCubit(
        MockWarehouseRepository(simulateFailure: true),
      );
      addTearDown(cubit.close);

      cubit.setNote('ملاحظة الائتمان');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      final failed = cubit.state as CreditRequestFailure;
      expect(failed.failure, isA<UnexpectedFailure>());
      expect(failed.note, 'ملاحظة الائتمان');
      expect(failed.creditStatus, CreditStatus.notActivated);

      await cubit.retry(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      final retried = cubit.state as CreditRequestFailure;
      expect(retried.note, 'ملاحظة الائتمان');
    });

    test('blank note submits with a null request note', () async {
      final repository = MockWarehouseRepository();
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      final state = cubit.state as CreditRequestSuccess;
      expect(state.request.note, isNull);
    });

    test('load holds the warehouse and returns to editing', () async {
      final cubit = CreditRequestCubit(MockWarehouseRepository());
      addTearDown(cubit.close);

      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      expect(cubit.warehouse?.id, MockWarehouseRepository.primaryWarehouseId);
      expect(cubit.state, isA<CreditRequestEditing>());
    });

    test('load failure emits the load error state', () async {
      final cubit = CreditRequestCubit(
        MockWarehouseRepository(simulateFailure: true),
      );
      addTearDown(cubit.close);

      await cubit.load(MockWarehouseRepository.primaryWarehouseId);

      final state = cubit.state as CreditRequestLoadError;
      expect(state.failure, isA<UnexpectedFailure>());
      expect(state.warehouseId, MockWarehouseRepository.primaryWarehouseId);
      expect(cubit.warehouse, isNull);
    });

    test(
      'a failed reload for another warehouse clears the previous one',
      () async {
        final cubit = CreditRequestCubit(MockWarehouseRepository());
        addTearDown(cubit.close);
        await cubit.load(MockWarehouseRepository.primaryWarehouseId);
        expect(cubit.warehouse?.id, MockWarehouseRepository.primaryWarehouseId);

        await cubit.load('wh-missing');

        expect(cubit.warehouse, isNull);
        final state = cubit.state as CreditRequestLoadError;
        expect(state.warehouseId, 'wh-missing');
      },
    );

    test('setNote edits only from editing and failure states', () async {
      // From Blocked: the note and the blocked verdict both stay.
      final blockedCubit = CreditRequestCubit(MockWarehouseRepository());
      addTearDown(blockedCubit.close);
      blockedCubit.setNote('قبل الحظر');
      await blockedCubit.submit(
        warehouseId: MockWarehouseRepository.activeWarehouseId,
        creditStatus: CreditStatus.active,
      );
      blockedCubit.setNote('بعد الحظر');
      final blocked = blockedCubit.state as CreditRequestBlocked;
      expect(blocked.note, 'قبل الحظر');

      // From Success: the sent request stays on screen.
      final successCubit = CreditRequestCubit(MockWarehouseRepository());
      addTearDown(successCubit.close);
      successCubit.setNote('طلب ناجح');
      await successCubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );
      successCubit.setNote('لا يجب أن تظهر');
      expect(successCubit.state, isA<CreditRequestSuccess>());

      // From Failure: editing is allowed and returns to the form.
      final failureCubit = CreditRequestCubit(
        MockWarehouseRepository(simulateFailure: true),
      );
      addTearDown(failureCubit.close);
      failureCubit.setNote('أول محاولة');
      await failureCubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );
      failureCubit.setNote('تصحيح بعد الفشل');
      final editing = failureCubit.state as CreditRequestEditing;
      expect(editing.note, 'تصحيح بعد الفشل');

      // From LoadError: the error stays so retry stays reachable.
      final loadErrorCubit = CreditRequestCubit(
        MockWarehouseRepository(simulateFailure: true),
      );
      addTearDown(loadErrorCubit.close);
      await loadErrorCubit.load(MockWarehouseRepository.primaryWarehouseId);
      loadErrorCubit.setNote('لا يجب أن تظهر');
      expect(loadErrorCubit.state, isA<CreditRequestLoadError>());
    });

    test(
      'setNote during loading and submitting never collapses them',
      () async {
        final gatedFetch = _GatedFetchRepository(MockWarehouseRepository());
        final loadingCubit = CreditRequestCubit(gatedFetch);
        addTearDown(loadingCubit.close);
        final loading = loadingCubit.load(
          MockWarehouseRepository.primaryWarehouseId,
        );
        loadingCubit.setNote('أثناء التحميل');
        expect(loadingCubit.state, isA<CreditRequestLoadingDetails>());
        gatedFetch.releaseStaleFetch();
        await loading;

        final gatedSend = _GatedWarehouseRepository(MockWarehouseRepository());
        final submittingCubit = CreditRequestCubit(gatedSend);
        addTearDown(submittingCubit.close);
        submittingCubit.setNote('قبل الإرسال');
        final sending = submittingCubit.submit(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          creditStatus: CreditStatus.notActivated,
        );
        submittingCubit.setNote('أثناء الإرسال');
        final submitting = submittingCubit.state as CreditRequestSubmitting;
        expect(submitting.note, 'قبل الإرسال');
        gatedSend.releaseCredit();
        await sending;
      },
    );

    test('send failure and rule block are logged without the note', () async {
      final logger = _RecordingLogger();
      final cubit = CreditRequestCubit(
        MockWarehouseRepository(simulateFailure: true),
        logger: logger,
      );
      addTearDown(cubit.close);

      cubit.setNote('ملاحظة سرية');
      await cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );

      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single, isNot(contains('ملاحظة سرية')));

      await cubit.submit(
        warehouseId: MockWarehouseRepository.activeWarehouseId,
        creditStatus: CreditStatus.active,
      );

      expect(logger.infos, hasLength(1));
      expect(logger.infos.single, contains('active'));
      expect(logger.infos.single, isNot(contains('ملاحظة سرية')));
    });

    test('a second submit while one is running is ignored', () async {
      final repository = _GatedWarehouseRepository(MockWarehouseRepository());
      final cubit = CreditRequestCubit(repository);
      addTearDown(cubit.close);

      cubit.setNote('طلب تجريبي');
      final first = cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );
      final second = cubit.submit(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        creditStatus: CreditStatus.notActivated,
      );
      repository.releaseCredit();
      await Future.wait(<Future<void>>[first, second]);

      expect(repository.creditCallCount, 1);
      expect(cubit.state, isA<CreditRequestSuccess>());
    });

    test(
      'editing the note while a send runs cannot file a second request',
      () async {
        final repository = _GatedWarehouseRepository(MockWarehouseRepository());
        final cubit = CreditRequestCubit(repository);
        addTearDown(cubit.close);

        cubit.setNote('طلب أول');
        final first = cubit.submit(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          creditStatus: CreditStatus.notActivated,
        );
        cubit.setNote('طلب ثانٍ');
        final second = cubit.submit(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          creditStatus: CreditStatus.notActivated,
        );
        repository.releaseCredit();
        await Future.wait(<Future<void>>[first, second]);

        expect(repository.creditCallCount, 1);
        expect(cubit.state, isA<CreditRequestSuccess>());
      },
    );
  });

  group('state equality', () {
    WarehouseDetails buildDetails() {
      return const WarehouseDetails(
        warehouse: Warehouse(
          id: 'wh-1',
          name: 'مخزن تجريبي',
          distanceKm: 2.5,
          coversArea: 'القاهرة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[
          WarehouseProduct(
            id: 'prod-1',
            name: 'منتج تجريبي',
            activeIngredient: 'مادة فعالة',
            pricePerPack: 100,
            discountPercent: 10,
            stockPacks: 5,
          ),
        ],
      );
    }

    test('loaded states with equal values compare equal', () {
      final first = WarehouseDetailsLoaded(
        details: buildDetails(),
        visibleProducts: buildDetails().products,
        query: '',
      );
      final second = WarehouseDetailsLoaded(
        details: buildDetails(),
        visibleProducts: buildDetails().products,
        query: '',
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('loaded states with a different query compare unequal', () {
      final first = WarehouseDetailsLoaded(
        details: buildDetails(),
        visibleProducts: buildDetails().products,
        query: '',
      );
      final second = WarehouseDetailsLoaded(
        details: buildDetails(),
        visibleProducts: buildDetails().products,
        query: 'بارا',
      );

      expect(first, isNot(second));
    });

    test('search empty states compare by details and query', () {
      expect(
        WarehouseDetailsSearchEmpty(details: buildDetails(), query: 'x'),
        WarehouseDetailsSearchEmpty(details: buildDetails(), query: 'x'),
      );
      expect(
        WarehouseDetailsSearchEmpty(details: buildDetails(), query: 'x'),
        isNot(WarehouseDetailsSearchEmpty(details: buildDetails(), query: 'y')),
      );
    });

    test('credit editing states compare by note', () {
      expect(
        const CreditRequestEditing(note: 'ملاحظة'),
        const CreditRequestEditing(note: 'ملاحظة'),
      );
      expect(
        const CreditRequestEditing(note: 'ملاحظة'),
        isNot(const CreditRequestEditing(note: 'أخرى')),
      );
    });

    test('credit success states compare by request value', () {
      expect(
        const CreditRequestSuccess(
          CreditActivationRequest(warehouseId: 'wh-1', note: 'ملاحظة'),
        ),
        const CreditRequestSuccess(
          CreditActivationRequest(warehouseId: 'wh-1', note: 'ملاحظة'),
        ),
      );
    });
  });
}
