# Feature template

A copyable skeleton for a feature. Replace `orders` / `Order` throughout and
delete what the feature does not need.

**The endpoint, the field names and the model below are placeholders.** No API
contract exists yet. Fill them in from the OpenAPI document when it arrives; do
not guess them from this file.

Read `core-foundation.md` first for what each core piece does and why.

---

## Folder layout

```
lib/features/orders/
  data/
    datasources/orders_remote_data_source.dart
    models/order_model.dart
    repositories/orders_repository_impl.dart
  domain/
    entities/order.dart
    repositories/orders_repository.dart
    usecases/load_orders.dart
    usecases/accept_order.dart
  presentation/
    cubit/orders_cubit.dart
    cubit/orders_state.dart
    pages/orders_page.dart
    widgets/order_card.dart
  orders_endpoints.dart
  orders_module.dart
```

The dependency arrow only ever points inward: `presentation → domain ← data`.
`domain` imports nothing from the other two — that is what makes a use case
testable without a Dio.

---

## 1. Endpoints

One file per feature, so a contract change is one place.

```dart
// lib/features/orders/orders_endpoints.dart

/// Paths for the orders API.
///
/// PLACEHOLDER — fill in from the OpenAPI document. Nothing below is confirmed.
abstract final class OrdersEndpoints {
  static const String list = '/orders';

  static String accept(String orderId) => '/orders/$orderId/accept';
}
```

---

## 2. Entity

What the app works with. No JSON, no `fromJson`, no nullable field that the UI
would then have to guard.

```dart
// lib/features/orders/domain/entities/order.dart
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';

class Order {
  const Order({
    required this.id,
    required this.reference,
    required this.status,
    required this.placedAt,
    required this.itemCount,
    required this.total,
  });

  final String id;
  final String reference;
  final OrderStatus status;
  final DateTime placedAt;
  final int itemCount;
  final double total;
}

enum OrderStatus {
  pending,
  accepted,
  dispatched,
  cancelled;

  /// Maps the domain status onto the design's status colours.
  AppStatus get appStatus => switch (this) {
    OrderStatus.pending => AppStatus.warning,
    OrderStatus.accepted => AppStatus.info,
    OrderStatus.dispatched => AppStatus.success,
    OrderStatus.cancelled => AppStatus.error,
  };
}
```

An `enum` rather than a `String`, so a status the UI does not handle is a
compile error instead of an unstyled pill. Keep `unknown` out of it: decide in
the model what an unrecognised value means.

---

## 3. Model

The DTO. It mirrors the API exactly, including names the app would not choose.

```dart
// lib/features/orders/data/models/order_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:pharmacist_app/features/orders/domain/entities/order.dart';

part 'order_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderModel {
  const OrderModel({
    required this.id,
    required this.reference,
    required this.status,
    required this.placedAt,
    required this.itemCount,
    required this.total,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  final String id;

  @JsonKey(name: 'reference_number')
  final String reference;

  final String status;

  @JsonKey(name: 'placed_at')
  final DateTime placedAt;

  @JsonKey(name: 'item_count')
  final int itemCount;

  @JsonKey(name: 'total_amount')
  final double total;

  Order toEntity() => Order(
    id: id,
    reference: reference,
    status: _status,
    placedAt: placedAt.toLocal(),
    itemCount: itemCount,
    total: total,
  );

  /// An unrecognised status is treated as pending, not dropped: a new backend
  /// status must never make an order disappear from the pharmacist's list.
  OrderStatus get _status => switch (status) {
    'accepted' => OrderStatus.accepted,
    'dispatched' => OrderStatus.dispatched,
    'cancelled' => OrderStatus.cancelled,
    _ => OrderStatus.pending,
  };
}
```

Run `dart run build_runner build` after adding or changing a model.

`toLocal()` in one place. Timestamps arrive in UTC; converting at the edge means
no widget has to remember to.

---

## 4. Data source

Talks to `ApiClient`. **Throws, never catches** — an exception here still knows
what went wrong, and a `Failure` built at this depth would have to carry the
status code anyway.

```dart
// lib/features/orders/data/datasources/orders_remote_data_source.dart
import 'package:pharmacist_app/core/network/api_client.dart';
import 'package:pharmacist_app/core/network/pagination/cursor_page.dart';
import 'package:pharmacist_app/features/orders/data/models/order_model.dart';
import 'package:pharmacist_app/features/orders/orders_endpoints.dart';

abstract interface class OrdersRemoteDataSource {
  Future<CursorPage<OrderModel>> fetchOrders(PageRequest request);

  Future<void> acceptOrder(String orderId, {String? idempotencyKey});
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<CursorPage<OrderModel>> fetchOrders(PageRequest request) async {
    final json = await _client.get<Map<String, dynamic>>(
      OrdersEndpoints.list,
      queryParameters: <String, dynamic>{
        if (request.cursor != null) 'cursor': request.cursor,
        'limit': request.limit,
      },
    );

    return CursorPage<OrderModel>(
      items: (json['data'] as List<dynamic>)
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      nextCursor: json['next_cursor'] as String?,
    );
  }

  @override
  Future<void> acceptOrder(String orderId, {String? idempotencyKey}) =>
      _client.post<void>(
        OrdersEndpoints.accept(orderId),
        // Pinned so the user's own retry is the same logical request, not a
        // second acceptance of the same order.
        idempotencyKey: idempotencyKey,
      );
}
```

---

## 5. Repository

The contract lives in `domain`, the implementation in `data`. It returns
`Result` and is **the one place an exception becomes a `Failure`**.

```dart
// lib/features/orders/domain/repositories/orders_repository.dart
abstract interface class OrdersRepository {
  Future<Result<CursorPage<Order>>> loadOrders(PageRequest request);

  Future<Result<void>> acceptOrder(String orderId, {String? idempotencyKey});
}
```

```dart
// lib/features/orders/data/repositories/orders_repository_impl.dart
class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remote, this._failureMapper);

  final OrdersRemoteDataSource _remote;
  final FailureMapper _failureMapper;

  @override
  Future<Result<CursorPage<Order>>> loadOrders(PageRequest request) async {
    try {
      final page = await _remote.fetchOrders(request);
      return Success(page.map((model) => model.toEntity()));
    } on Object catch (error) {
      return FailureResult(_failureMapper.map(error));
    }
  }

  @override
  Future<Result<void>> acceptOrder(
    String orderId, {
    String? idempotencyKey,
  }) async {
    try {
      await _remote.acceptOrder(orderId, idempotencyKey: idempotencyKey);
      return const Success<void>(null);
    } on Object catch (error) {
      return FailureResult(_failureMapper.map(error));
    }
  }
}
```

`on Object` deliberately: a `FormatException` from a field the contract changed
is as much a failure as a 500, and letting it escape crashes the app on a screen
that was already handling errors.

---

## 6. Use case

One operation, one class. `call` so it reads as a function.

```dart
// lib/features/orders/domain/usecases/load_orders.dart
class LoadOrders implements UseCase<CursorPage<Order>, PageRequest> {
  const LoadOrders(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<CursorPage<Order>>> call(PageRequest input) =>
      _repository.loadOrders(input);
}
```

```dart
// lib/features/orders/domain/usecases/accept_order.dart
class AcceptOrder implements UseCase<void, AcceptOrderInput> {
  const AcceptOrder(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<void>> call(AcceptOrderInput input) => _repository.acceptOrder(
    input.orderId,
    idempotencyKey: input.idempotencyKey,
  );
}

class AcceptOrderInput {
  const AcceptOrderInput({required this.orderId, this.idempotencyKey});

  final String orderId;
  final String? idempotencyKey;
}
```

A use case that only forwards still earns its place: the cubit depends on one
operation rather than on a repository with six, and a rule that arrives later —
a permission check, a confirmation — has somewhere to go that is not a widget.

---

## 7. State

```dart
// lib/features/orders/presentation/cubit/orders_state.dart
class OrdersState {
  const OrdersState({
    this.orders = const ViewState<CursorPage<Order>>.initial(),
    this.acceptance = const SubmissionState.idle(),
    this.isLoadingMore = false,
  });

  final ViewState<CursorPage<Order>> orders;
  final SubmissionState acceptance;
  final bool isLoadingMore;

  OrdersState copyWith({
    ViewState<CursorPage<Order>>? orders,
    SubmissionState? acceptance,
    bool? isLoadingMore,
  }) => OrdersState(
    orders: orders ?? this.orders,
    acceptance: acceptance ?? this.acceptance,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );
}
```

Two independent states, because the pharmacist can be accepting one order while
the list is still what it was. `isLoadingMore` is separate from
`ViewState.loading` for the same reason: fetching page two must not replace the
list with a spinner.

---

## 8. Cubit

Holds no `BuildContext`, no widget, no localisation. It emits state; the page
decides how that looks.

```dart
// lib/features/orders/presentation/cubit/orders_cubit.dart
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._loadOrders, this._acceptOrder) : super(const OrdersState());

  final LoadOrders _loadOrders;
  final AcceptOrder _acceptOrder;

  Future<void> load() async {
    emit(state.copyWith(orders: const ViewState<CursorPage<Order>>.loading()));

    final result = await _loadOrders(const PageRequest.first());

    emit(
      state.copyWith(
        orders: result.fold(
          onSuccess: (page) => page.isEmpty
              ? const ViewState<CursorPage<Order>>.empty()
              : ViewState<CursorPage<Order>>.success(page),
          onFailure: ViewState<CursorPage<Order>>.failure,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    final current = state.orders.valueOrNull;
    if (current == null || state.isLoadingMore) {
      return;
    }

    final request = PageRequest.after(current);
    if (request == null) {
      return; // Last page.
    }

    emit(state.copyWith(isLoadingMore: true));

    final result = await _loadOrders(request);

    emit(
      result.fold(
        // A failed page two leaves page one on screen. Replacing a loaded list
        // with an error because the *next* page failed loses what worked.
        onSuccess: (page) => state.copyWith(
          orders: ViewState<CursorPage<Order>>.success(
            current.followedBy(page),
          ),
          isLoadingMore: false,
        ),
        onFailure: (_) => state.copyWith(isLoadingMore: false),
      ),
    );
  }

  Future<void> accept(String orderId) async {
    if (state.acceptance is SubmissionInProgress) {
      return; // Guard against a double tap; a second request is a second order.
    }

    // Minted once and reused, so a retry of *this* acceptance is recognised by
    // the backend as the same one.
    final key = IdempotencyKey.generate();

    emit(state.copyWith(acceptance: const SubmissionState.inProgress()));

    final result = await _acceptOrder(
      AcceptOrderInput(orderId: orderId, idempotencyKey: key),
    );

    emit(
      state.copyWith(
        acceptance: result.fold(
          onSuccess: (_) => const SubmissionState.succeeded(),
          onFailure: SubmissionState.failed,
        ),
      ),
    );

    if (result.isSuccess) {
      await load();
    }
  }
}
```

---

## 9. Page

```dart
// lib/features/orders/presentation/pages/orders_page.dart
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OrdersCubit>(
    create: (_) => serviceLocator<OrdersCubit>()..load(),
    child: const _OrdersView(),
  );
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  @override
  Widget build(BuildContext context) => BlocListener<OrdersCubit, OrdersState>(
    listenWhen: (previous, current) =>
        previous.acceptance != current.acceptance,
    listener: _onAcceptanceChanged,
    child: AppScaffold(
      title: context.l10n.ordersTitle,
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) => ViewStateBuilder<CursorPage<Order>>(
          state: state.orders,
          emptyTitle: context.l10n.ordersEmptyTitle,
          emptyMessage: context.l10n.ordersEmptyMessage,
          onRetry: context.read<OrdersCubit>().load,
          onSuccess: (context, page) => RefreshIndicator(
            onRefresh: context.read<OrdersCubit>().load,
            child: ListView.separated(
              padding: const EdgeInsetsDirectional.only(
                bottom: AppSpacing.xxl,
              ),
              itemCount: page.items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  OrderCard(order: page.items[index]),
            ),
          ),
        ),
      ),
    ),
  );

  void _onAcceptanceChanged(BuildContext context, OrdersState state) {
    final acceptance = state.acceptance;

    if (acceptance is SubmissionSucceeded) {
      AppSnackBar.success(context, context.l10n.ordersAccepted);
    } else if (acceptance is SubmissionFailed) {
      AppSnackBar.error(
        context,
        // Prefers the backend's own sentence; it knows why this order was
        // refused and the bundled string does not.
        serviceLocator<FailureMessageResolver>().resolve(
          acceptance.failure,
          context.l10n,
        ),
      );
    }
  }
}
```

No `switch` over the view state, no spinner, no empty check, no error wording.
`ViewStateBuilder` handles all five cases; the page said how only where this
screen differs.

`BlocListener` for the acceptance and `BlocBuilder` for the list: a snack bar is
an event, and a builder that fires it would fire it again on the next rebuild.

---

## 10. A feature widget

```dart
// lib/features/orders/presentation/widgets/order_card.dart
class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppCard(
      onTap: () => context.pushNamed(
        AppRoutes.orderDetailName,
        pathParameters: <String, String>{'id': order.id},
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.reference,
                  style: AppTypography.bodyLargeSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                  // Arabic pharmacy names run long; wrapping here breaks the
                  // row height, so the reference truncates instead.
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppStatusPill(
                status: order.status.appStatus,
                label: order.status.label(context.l10n),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppFormatters.of(Localizations.localeOf(context)).dateTime(order.placedAt),
            style: AppTypography.captionRegular.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
```

Every colour from `context.appColors`, every gap from `AppSpacing`, every style
from `AppTypography`, every glyph from `AppIcons` through `AppIcon`. No
literal, no `Colors.`, no `Icon`/`IconData`.

---

## 11. Module registration

```dart
// lib/features/orders/orders_module.dart
void registerOrdersModule() {
  serviceLocator
    ..registerSingleton<OrdersRemoteDataSource>(
      OrdersRemoteDataSourceImpl(serviceLocator<ApiClient>()),
    )
    ..registerSingleton<OrdersRepository>(
      OrdersRepositoryImpl(
        serviceLocator<OrdersRemoteDataSource>(),
        serviceLocator<FailureMapper>(),
      ),
    )
    ..registerSingleton<LoadOrders>(LoadOrders(serviceLocator()))
    ..registerSingleton<AcceptOrder>(AcceptOrder(serviceLocator()))
    // A factory: one cubit per screen. A singleton cubit is the last visit's
    // state showing up on the next one.
    ..registerFactory<OrdersCubit>(
      () => OrdersCubit(serviceLocator(), serviceLocator()),
    );
}
```

Then one line in `lib/app/di/service_locator.dart`:

```dart
void registerFeatureModules() {
  registerOrdersModule();
}
```

---

## 12. Routes

```dart
// lib/app/router/app_routes.dart
static const String orders = '/orders';
static const String ordersName = 'orders';
```

```dart
// lib/app/router/app_router.dart
GoRoute(
  path: AppRoutes.orders,
  name: AppRoutes.ordersName,
  builder: (context, state) => const OrdersPage(),
),
```

---

## 13. Strings

Both files, same keys, then `flutter gen-l10n`.

```jsonc
// lib/l10n/app_en.arb
"ordersTitle": "Orders",
"@ordersTitle": { "description": "Title of the orders list screen" },
"ordersEmptyTitle": "No orders yet",
"@ordersEmptyTitle": { "description": "Shown when the orders list is empty" },
"ordersAccepted": "Order accepted",
"@ordersAccepted": { "description": "Confirmation after accepting an order" }
```

```jsonc
// lib/l10n/app_ar.arb
"ordersTitle": "الطلبات",
"ordersEmptyTitle": "لا توجد طلبات بعد",
"ordersAccepted": "تم قبول الطلب"
```

Arabic carries no `@` descriptions; English is the template.

---

## 14. Tests

Three files per feature. Mocks with `mocktail`, cubits with `bloc_test`, widgets
through `testHarness`.

```dart
// test/features/orders/orders_cubit_test.dart
class _MockLoadOrders extends Mock implements LoadOrders {}

void main() {
  late _MockLoadOrders loadOrders;

  setUpAll(() => registerFallbackValue(const PageRequest.first()));

  setUp(() => loadOrders = _MockLoadOrders());

  blocTest<OrdersCubit, OrdersState>(
    'emits empty when the first page has no items',
    build: () {
      when(() => loadOrders(any())).thenAnswer(
        (_) async => const Success(CursorPage<Order>(items: <Order>[])),
      );
      return OrdersCubit(loadOrders, _MockAcceptOrder());
    },
    act: (cubit) => cubit.load(),
    expect: () => <Matcher>[
      isA<OrdersState>().having((s) => s.orders, 'orders', isA<ViewLoading>()),
      // `empty`, not `success([])` — the screen shows an illustration, not a
      // blank list.
      isA<OrdersState>().having((s) => s.orders, 'orders', isA<ViewEmpty>()),
    ],
  );

  blocTest<OrdersCubit, OrdersState>(
    'keeps the loaded list when the next page fails',
    // … page one succeeds, page two returns a FailureResult
  );
}
```

```dart
// test/features/orders/orders_page_test.dart
testWidgets('shows the empty state in Arabic', (tester) async {
  await tester.pumpWidget(testHarness(const OrdersPage()));
  await tester.pumpAndSettle();

  final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
  expect(find.text(l10n.ordersEmptyTitle), findsOneWidget);
});
```

Worth a test in every feature:

- Empty is `empty`, not an empty success.
- A failed page two leaves page one on screen.
- A double tap produces one request.
- Both locales render without overflow.
- The failure's `serverMessage` is what the user is shown.

---

## Checklist

- [ ] Endpoints in one file, marked as from the contract
- [ ] Entity with an `enum` status, no JSON
- [ ] Model mirrors the API; `build_runner` run; `toLocal()` on timestamps
- [ ] Data source throws, never catches
- [ ] Repository returns `Result`; the only `catch`
- [ ] Use case per operation
- [ ] `ViewState` for the screen, `SubmissionState` for the action
- [ ] Cubit holds no context and guards double submits
- [ ] Page uses `ViewStateBuilder`; no `switch`, no literal values
- [ ] Mutations send an idempotency key
- [ ] Module registered; cubit a factory
- [ ] Route added
- [ ] Strings in both ARB files; `gen-l10n` run
- [ ] Cubit and widget tests, both locales
- [ ] `flutter analyze` clean, `flutter test` passing
