# Pharmacist app — core foundation

Everything under `lib/core` and `lib/app`: what it is, why it is shaped that
way, and how a feature uses it.

Nothing here knows about a screen. A feature depends on the core; the core never
depends on a feature. Where the core needs something a feature owns — a session
token, a refresh endpoint, an authentication status — it declares an interface
and the feature supplies the implementation through the service locator.

---

## 1. Folder structure

```
lib/
  app/                      Composition: what this app is made of.
    app.dart                Root widget: theme, locale, router. Nothing else.
    bootstrap.dart          Error handlers, Bloc observer, runApp.
    di/service_locator.dart The only place that chooses implementations.
    router/                 Routes and the navigation graph.

  core/
    app_info/               Running version, build, platform; the update gate.
    config/                 Build-time configuration from --dart-define.
    error/                  Failure, AppException, their mappers, crash reporter.
    extensions/             BuildContext, String, DateTime helpers.
    lifecycle/              Foreground and background callbacks.
    localization/           Supported locales, the locale controller, formatters.
    logging/                The AppLogger interface and its console sink.
    network/                Dio, interceptors, pagination, uploads.
    notifications/          Push notification interface.
    observers/              The Bloc observer.
    permissions/            Camera, photos, location, notifications.
    presentation/
      layout/               Breakpoints and responsive helpers.
      state/                ViewState and SubmissionState.
      widgets/              The shared widget library.
    result/                 Result<T>, the repository return type.
    storage/                Preferences and secure storage.
    theme/
      tokens/               The design tokens.
      app_theme.dart        ThemeData built from the tokens.
      app_status_colors.dart The colour ThemeExtension.
    usecase/                The UseCase interface.
    validation/             Form validators.

  features/<feature>/       One folder per feature; see feature-template.md.
  l10n/                     ARB files and their generated localisations.
```

---

## 2. Design tokens

`lib/core/theme/tokens/` holds the values transcribed from the Figma file
"Dawaa". They are written out, not derived from a seed: a reviewer compares a
screen against the file by hex, and `ColorScheme.fromSeed` would substitute
tones nobody approved.

Import the barrel:

```dart
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
```

| File                 | What it holds                                                   |
| -------------------- | --------------------------------------------------------------- |
| `app_colors.dart`    | Surfaces, text, borders, icons, actions, the status families      |
| `app_typography.dart`| Every text style, plus `AppFontWeight`, `AppFontSize`, `textTheme` |
| `app_spacing.dart`   | 0, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 and the page margins      |
| `app_radius.dart`    | 8, 12, 16, 24, 999 plus role aliases (`button`, `field`, `card`)  |
| `app_dimensions.dart`| Component heights, icon sizes, breakpoints                        |
| `app_shadows.dart`   | The one card shadow in the design                                 |
| `app_borders.dart`   | The two border widths as `BorderSide` values                      |
| `app_icons.dart`     | Every glyph, named for its role                                   |
| `app_icon_data.dart` | `AppIconData`: an icon's asset path and whether it is directional |
| `app_durations.dart` | Animation timings, the search debounce, the snack bar dwell       |

### Rules

**Never write a literal.** `16` in a padding is a value nobody can trace;
`AppSpacing.md` is. If no step fits, the design is the thing to question.

**Never name an icon file at a call site.** The artwork is Phosphor Icons
(Regular), the set the design draws from, bundled as SVG under `assets/icons/`.
A screen names a *role* — `AppIcons.order` — and `app_icons.dart` decides which
drawing that role gets. When the design changes a glyph, it changes in one
place.

Flutter's `Icon` and `IconData` are not used anywhere in this app: an
`IconData` is a codepoint in a font and cannot render an SVG. There is one icon
vocabulary (`AppIconData`) and one widget that draws it (`AppIcon`).

**Read colours from the theme, not from `AppColors`, inside widgets.**

```dart
// In a widget:
final colors = context.appColors;
Text(label, style: AppTypography.bodyRegular.copyWith(color: colors.textPrimary));

// In the theme itself, or in a const:
const AppIcon(AppIcons.order, color: AppColors.iconAccent);
```

`context.appColors` returns `AppColorsExtension`, the `ThemeExtension` that
carries what `ColorScheme` has no slot for: the status families, the
surfaces, the neutral text greys, the two border weights and the shimmer.

### Status colours

A status is never one colour. `StatusPalette` carries four — `base` (the glyph),
`background` (the fill), `border`, and `foreground` (text on the fill, a darker
tone than `base` because the design's warning yellow is legible as an icon and
not as a sentence). Pass the palette, never three of the four by hand:

```dart
final palette = AppStatus.warning.resolve(context);
```

The families are `success`, `warning`, `error`, `info`, `prescription` and
`neutral` (a draft or an archived row, which has no status at all).
`prescription` sits outside the good/bad ramp deliberately: a prescription being
attached is neither good news nor bad.

### Typography

Readex Pro is bundled as four static weights in `assets/fonts/`, not fetched
with `google_fonts`. The first screen a pharmacist sees is Arabic, and a font
downloaded at launch means that screen renders in a fallback face — or not at
all on a cold start with no connection.

Only 400, 500, 600 and 700 exist. Any other weight is synthesised by the engine,
which on Arabic looks like a different typeface.

### Icons

```dart
AppIcon(AppIcons.order)                              // 24pt, ambient colour
AppIcon(AppIcons.camera, size: AppDimensions.iconSm) // 20pt
AppIcon(AppIcons.error, color: colors.error.base)
AppIcon(AppIcons.search, semanticLabel: l10n.actionSearch)
```

`AppIcon` is the app's only icon widget. Three things it does for you:

- **Colour follows the ambient `IconTheme`** when you pass none, so an icon
  inside a button, a list tile or an app bar takes that surface's colour.
- **It is invisible to screen readers unless labelled.** Pass `semanticLabel`
  only when the icon is the *only* thing carrying its meaning. An icon next to
  its own label would otherwise be announced twice.
- **A missing asset renders an empty box** rather than throwing — it asserts in
  debug, so a bad path fails the test suite, not a pharmacist's order screen.

**Adding an icon:** drop the SVG into `assets/icons/`, declare it in
`pubspec.yaml` (file by file, not as a directory — see the fonts note), and add
a role constant to `app_icons.dart` and to its `all` list. Never reference a
path from a screen. `app_icons_test.dart` fails if a role points at a file that
does not exist, or if a bundled glyph is used by no role.

### Dark theme

There isn't one. The design defines no dark palette, so `AppTheme.dark` returns
the light theme. Inventing a dark ramp would ship a second, unreviewed design.

---

## 3. The widget library

`lib/core/presentation/widgets/`, one import:

```dart
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
```

A screen that reaches past the barrel for a bare `ElevatedButton` or `TextField`
is a screen that will drift from the design.

| Widget | Notes |
| ------ | ----- |
| `AppScaffold` | The page frame. Owns the background, header, page margin (16 phone / 32 tablet), the content-width cap and the bottom bar. |
| `AppButton` | `.filled` `.outline` `.text` `.danger` × large/medium/small. `isLoading` shows a spinner **and detaches the callback**. |
| `AppIconButton` | `tooltip` is required; it doubles as the accessibility label. Optional count badge. |
| `AppTextField` | Label above the box. `forceLtr` for phone numbers and licence codes. |
| `AppPasswordField` | Reveal toggle, no autocorrect, forced LTR. |
| `AppSearchField` | Debounced; owns its timer; disposes a controller only if it created it. |
| `AppDropdownField<T>` | Generic over the value, with an `itemLabel` for the text. |
| `AppCheckboxTile` / `AppRadioGroup<T>` / `AppSwitchTile` | The whole row is the tap target. |
| `AppCard` | Paints the design's shadow rather than Material elevation, which would tint the surface. |
| `AppSectionHeader`, `AppDivider` | Section heading with an optional text action; inset rule. |
| `AppStatusPill` | A state in words plus colour — never colour alone. `.chip` for the smaller variant. |
| `AppBadge` | A count. Use a pill wherever the meaning matters. |
| `AppStatusBanner` | A persistent inline notice. Announced as a live region. |
| `AppDialog` | `confirm` returns a three-way `AppDialogResult`; `inform`; `whileBusy` closes in a `finally`. |
| `AppBottomSheet` | Adds the keyboard inset; caps at 90% of the screen. |
| `AppSnackBar` | Removes the current snack bar before showing the next. |
| `AppLoadingIndicator` | Carries an accessibility label. |
| `AppShimmer` / `AppShimmerBox` / `AppListShimmer` | Hand written; honours `disableAnimations`. |
| `AppMessageState` | `.empty` `.error` `.offline` `.forFailure`. |
| `AppListTile`, `AppNetworkImage` | Row and image with all three states handled. |
| `ViewStateBuilder<T>` | Renders a `ViewState` so no screen writes the switch. |

### Two behaviours worth knowing

**A loading button blocks its own tap.** A button that merely *looks* busy while
still accepting taps is how one warehouse order gets accepted twice — and the
idempotency key does not help, because two taps are two requests with two keys.

**An empty list is not a failure.** `AppMessageState.empty` has no retry button.
Offering "try again" for a request that worked teaches the pharmacist that the
button does nothing, so when something really has failed they no longer trust it.

---

## 4. State

Two types, in `lib/core/presentation/state/`.

`ViewState<T>` — what a screen is showing: `initial`, `loading`, `success(T)`,
`empty`, `failure(Failure)`. **`empty` is a case, not `success(<T>[])`.**
Collapsing the two pushes an `if (items.isEmpty)` into every screen, which is
how one list ends up with an illustration and another with a blank page.

`SubmissionState` — what an action is doing: `idle`, `inProgress`, `succeeded`,
`failed(Failure)`. Separate from `ViewState` because the two answer different
questions at once: a pharmacist looking at a loaded order can tap "accept" and
have that request in flight, and the screen must keep showing the order while
the button shows a spinner.

```dart
class OrdersState {
  const OrdersState({
    this.orders = const ViewState<List<Order>>.initial(),
    this.acceptance = const SubmissionState.idle(),
  });

  final ViewState<List<Order>> orders;
  final SubmissionState acceptance;
}
```

Build a list state with `items.toViewState<Order>()`, which picks `empty` or
`success` for you.

---

## 5. Networking

`lib/core/network/`. **No API contract exists yet** — the OpenAPI document is
still owed by the backend team — so nothing here names an endpoint. It is
plumbing that real contracts drop into.

### Interceptor order

The order in `DioFactory` is the behaviour:

1. `ClientInfoInterceptor` — `X-App-Version`, `X-App-Build`, `X-App-Platform`.
2. `LocaleInterceptor` — `Accept-Language`, read through a callback so an
   in-app language switch takes effect on the next request.
3. `IdempotencyInterceptor` — mints `Idempotency-Key` and **stores it on
   `options.extra`**. Must come before the two below, which re-enter with the
   same options and have to find the same key there.
4. `AuthInterceptor` — attaches the bearer; on a 401 refreshes once through the
   coordinator and replays.
5. `RetryInterceptor` — exponential backoff with jitter.
6. `LoggingInterceptor` — development only, last, so it records what actually
   goes out.

### Idempotency

The key is generated once per logical request and reused across retries. A
pharmacist accepts an order, the response is lost to a dropped connection, the
retry goes out — with the same key the backend recognises the second attempt as
the first and the order is accepted once. With a fresh key it is accepted twice,
and the pharmacy owes for stock it did not order.

This is why a retry re-enters through `dio.fetch(options)` with the original
`RequestOptions` and never rebuilds them.

To pin a key — the user tapping a retry button themselves, resuming the same
logical operation:

```dart
await apiClient.post<void>(path, data: body, idempotencyKey: previousKey);
```

### Retry

Retries timeouts, connection errors, and 408 / 429 / 502 / 503 / 504 only. A 400
or 422 is the payload being wrong; repeating it produces the same answer while
making the user wait for it twice. A 401 belongs to `AuthInterceptor`.

Backoff is exponential **with full jitter**. Without jitter every client that
hit the same 503 retries at the same instant, and the backend that was briefly
overloaded is overloaded again by the retries.

### Token refresh

`TokenRefreshCoordinator` de-duplicates concurrent refreshes. A screen fires
three requests, the token has just expired, all three come back 401. Without the
coordinator each one starts its own refresh, the second and third present a
refresh token the first has already consumed, the backend rejects them as
replayed, and the app signs the pharmacist out mid-task — a bug that only
appears on a screen that loads more than one thing at once, which is every
screen.

The authentication feature implements `TokenRefresher`. The endpoint is
deliberately absent until the contract exists; `UnavailableTokenRefresher` is
registered meanwhile and reports `failed`, never `sessionExpired`: with no
refresh wired up, a 401 means the app cannot renew, not that the session was
revoked.

### Pagination

`CursorPage<T>` and `PageRequest`. Cursor rather than offset, because these
lists change while they are being read: with `?page=2`, a new order arriving
between two requests shifts every row down one and page two repeats the last row
of page one.

```dart
final next = PageRequest.after(currentPage);
if (next != null) {
  final page = await repository.loadOrders(next);
  emit(state.copyWith(orders: ViewState.success(currentPage.followedBy(page))));
}
```

`followedBy` takes the newer page's cursor. `PageRequest.after` returns `null` on
the last page, so a caller cannot loop.

`CursorPage` makes no JSON assumptions — each data source builds one from
whatever its endpoint returns.

### Uploads

`UploadFile` holds **bytes, not a path**, and that is a requirement. A
prescription photographed in the app must never be written to disk: it is a
patient's medical record, the gallery and the cache directory are both readable
by a backup, and a file deleted after upload is still recoverable.

```dart
await apiClient.upload<void>(
  path,
  files: <String, UploadFile>{'prescription': file},
  fields: <String, dynamic>{'order_id': orderId},
  onSendProgress: (sent, total) => emit(state.copyWith(progress: sent / total)),
  cancelToken: cancelToken,
);
```

`UploadLimits` caps images at 1.5 MB (compressed before sending) and documents at
10 MB. The backend enforces its own limits; these only have to be no larger.

### Network status

`NetworkStatus` reports whether the device has a network *path*. **A path is not
proof of reachability** — the platform says "connected" for Wi-Fi behind a
captive portal and for a mobile connection with no data left. Use it to choose
the wording of a failure the app already has, and to retry when the device comes
back. Never as a gate in front of every call.

---

## 6. Errors

```
Data source throws        AppException   (ServerException, NetworkException, …)
Repository catches        FailureMapper
Presentation receives     Failure        (sealed; switch is exhaustive)
Screen renders            FailureMessageResolver → a sentence
```

`Failure` carries three different things:

- `errorCode` — the backend's machine readable `error_code`. What a screen
  branches on. Read it with `failure.errorCode`, no `switch` needed.
- `serverMessage` — the backend's own localised sentence. **What the user
  reads.**
- `debugMessage` — for the log. Never reaches a screen.

`FailureMessageResolver` **prefers the server's message** and falls back to a
bundled string. The backend knows why *this* order was refused — "this order has
already been dispatched" — and the bundled string does not. Discarding it leaves
the pharmacist with "something went wrong" for an error that was described
precisely.

`FailureDetails` adds `isRetryable`, which is what decides whether a screen
offers a retry button at all, and `isCancellation`, which must never be reported
as an error: the user abandoned the request themselves.

`CrashReporter` is an interface over the reporting SDK. **No content, token or
patient data goes into a report** — not request or response bodies, not a
patient's name or phone number, not the contents of an uploaded file.
Breadcrumbs are screen names and identifiers.

---

## 7. Localization and RTL

Arabic is the primary language and the fallback. `LocaleController` is the single
source of truth: `app.dart` rebuilds from it and the `Accept-Language` header is
read from it, so the interface and the server's messages cannot end up in
different languages. The choice is persisted.

```dart
await context.read<LocaleController>().change(AppLocalizationConfig.english);
```

Direction comes from the locale, so no screen handles it. Three things to know:

- **Use directional insets.** `EdgeInsetsDirectional`, `PositionedDirectional`,
  `AlignmentDirectional` — never `left` and `right`.
- **Directional glyphs flip themselves.** `AppIcons.back`, `forward` and
  `chevronEnd` are declared `isDirectional: true`, and `AppIcon` mirrors them.
  Do not mirror them again. Everything else — a camera, a bell, a check — is
  deliberately *not* directional, so it is never flipped by accident.
- **Force LTR for numbers that are read left to right in Arabic too** — phone
  numbers, licence codes, IBANs: `AppTextField(forceLtr: true)`.

`AppFormatters.of(locale)` formats dates in the user's language and **numbers
always in
Western digits**, in both. Arabic in Egypt is written with Western digits in
commercial contexts — invoices, price lists, pharmacy shelves — and Arabic-Indic
digits on a price would read as foreign. The counterpart is
`'٥'.withWesternDigits`, which converts the other way for anything typed: without
it, a quantity entered on an Arabic keyboard parses to `null` and the field
rejects a number the pharmacist can see on the screen.

Add a string to **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then
`flutter gen-l10n`. The English file carries the `@key` descriptions.

---

## 8. Validation

`Validators` saves a round trip and nothing more. **The backend is the authority
on every rule in it.** A passing validator is never permission to skip handling a
`ValidationFailure`, and no rule belongs here that the backend does not also
enforce — the client is the copy an attacker controls.

```dart
final validators = Validators(context.l10n);

AppTextField(
  label: context.l10n.fieldPhone,
  forceLtr: true,
  keyboardType: TextInputType.phone,
  validator: validators.phone,
);
```

---

## 9. Responsive layout

`ScreenSize` is resolved from the **shortest side**, not the width. A phone held
sideways is 800 points wide and still a phone: it has a tablet's width and none
of its room, and a two-column layout on it leaves each column too short to show a
row.

```dart
final columns = context.responsive(phone: 1, tablet: 2, wide: 3);
```

`AppScaffold` already applies the page margin and the content cap. Use
`ResponsiveBuilder` only when the *arrangement* differs — a list beside a detail
pane instead of one that pushes it. For a value that merely changes, use
`context.responsive`: a second subtree for a number loses the state of everything
in it when the device rotates.

---

## 10. Dependency injection

`lib/app/di/service_locator.dart`, written by hand. No `injectable`, no
annotations, no generated wiring. The whole graph can be read top to bottom, the
order of construction is visible, and nothing has to be regenerated to add a
dependency. Keep it that way.

A feature registers its own dependencies in its own file and adds one call to
`registerFeatureModules()`. Repositories, data sources and use cases are
singletons; **cubits are factories** — a cubit holds the state of one screen, and
a singleton cubit is that screen's state leaking into the next visit to it.

---

## 11. Routing

`go_router`, declarative, so a deep link from a push notification resolves to the
same destination as in-app navigation.

The authentication gate is wired but empty: `AppRouter.create` takes an
`AuthenticationStatus` and passes it as `refreshListenable`, so when the session
ends mid-use the router re-evaluates and every open screen leaves. The redirect
itself is a no-op until the auth feature declares `loginPath` and the first
protected route — a path invented now is one the backend's deep links and push
payloads would have to match later.

`AppRouteObserver` logs route names only, never a query string or an `extra`: a
notification deep link can carry an order or a patient identifier.

---

## 12. Testing

`flutter test` from `pharmacist_app/`.

Every widget test goes through `test/support/test_harness.dart`, which supplies
the real theme and the real localisations. A widget reading `context.appColors`
throws without them, and a test that builds its own `ThemeData()` is testing the
widget in a theme the app never uses. The harness defaults to Arabic.

```dart
await tester.pumpWidget(testHarness(const MyWidget()));
await tester.pumpWidget(testHarness(const MyWidget(), locale: const Locale('en')));
```

Test both languages for anything that lays out or wraps text.

> **On this checkout:** the repository lives on a non-APFS volume, so macOS
> writes `._` sidecar files that the Dart test loader tries to parse as UTF-8 and
> chokes on. If `flutter test` or `flutter gen-l10n` fails with "Failed to decode
> data using encoding 'utf-8'", run `find . -name "._*" -delete` first. They are
> already git-ignored.

---

## 13. How to add a feature

Worked through with a list of warehouse orders. The paths and models are
illustrative — **no endpoint here is real**, and inventing one is the thing not
to copy.

### 1. The model

`features/orders/data/models/order_model.dart` — a DTO that mirrors the API, and
`features/orders/domain/entities/order.dart` — what the app works with. Two
types, because a rename in the API should not reach a widget.

### 2. The data source

```dart
// features/orders/data/datasources/orders_remote_data_source.dart
abstract interface class OrdersRemoteDataSource {
  Future<CursorPage<OrderModel>> fetchOrders(PageRequest request);
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<CursorPage<OrderModel>> fetchOrders(PageRequest request) async {
    final json = await _client.get<Map<String, dynamic>>(
      OrdersEndpoints.list, // declared by this feature, from the real contract
      queryParameters: <String, dynamic>{
        'cursor': request.cursor,
        'limit': request.limit,
      },
    );

    // The field names come from the contract; CursorPage assumes none.
    return CursorPage<OrderModel>(
      items: (json['data'] as List<dynamic>)
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      nextCursor: json['next_cursor'] as String?,
    );
  }
}
```

The data source throws. It does not catch.

### 3. The repository

```dart
// features/orders/data/repositories/orders_repository_impl.dart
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
      // The one place an exception becomes a Failure.
      return FailureResult(_failureMapper.map(error));
    }
  }
}
```

### 4. The use case

```dart
// features/orders/domain/usecases/load_orders.dart
class LoadOrders implements UseCase<CursorPage<Order>, PageRequest> {
  const LoadOrders(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Result<CursorPage<Order>>> call(PageRequest input) =>
      _repository.loadOrders(input);
}
```

### 5. The cubit

```dart
// features/orders/presentation/cubit/orders_cubit.dart
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._loadOrders) : super(const OrdersState());

  final LoadOrders _loadOrders;

  Future<void> load() async {
    emit(state.copyWith(orders: const ViewState<CursorPage<Order>>.loading()));

    final result = await _loadOrders(const PageRequest.first());

    emit(
      state.copyWith(
        orders: result.fold(
          // `empty` is its own case, never a zero-length success.
          onSuccess: (page) => page.isEmpty
              ? const ViewState<CursorPage<Order>>.empty()
              : ViewState<CursorPage<Order>>.success(page),
          onFailure: ViewState<CursorPage<Order>>.failure,
        ),
      ),
    );
  }
}
```

### 6. The page

```dart
// features/orders/presentation/pages/orders_page.dart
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
  Widget build(BuildContext context) => AppScaffold(
    title: context.l10n.ordersTitle,
    body: BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) => ViewStateBuilder<CursorPage<Order>>(
        state: state.orders,
        emptyTitle: context.l10n.ordersEmptyTitle,
        onRetry: context.read<OrdersCubit>().load,
        onSuccess: (context, page) => ListView.separated(
          itemCount: page.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => OrderCard(order: page.items[index]),
        ),
      ),
    ),
  );
}
```

No `switch` over the state, no spinner, no empty check, no error wording. All
five cases are handled, and the screen said how only where it differs.

### 7. Register it

```dart
// features/orders/orders_module.dart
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
    // A factory: one cubit per screen, not one per app.
    ..registerFactory<OrdersCubit>(() => OrdersCubit(serviceLocator()));
}
```

Then add `registerOrdersModule();` to `registerFeatureModules()`.

### 8. Strings, routes, tests

Add the keys to both ARB files and regenerate. Add the path and name to
`AppRoutes` and the `GoRoute` to `AppRouter`. Test the cubit with `bloc_test` and
the page with `testHarness` in both languages.

See `feature-template.md` for the skeleton to copy.

---

## 14. Still open

Not decisions this foundation has made — decisions it is waiting on.

- **The API contract.** No endpoint, request or response model exists. Every
  example above is illustrative.
- **The refresh endpoint**, and so the real `TokenRefresher`.
- **The version endpoint** that supplies the minimum supported version.
  `VersionGate` is pure and tested; nothing fetches for it.
- **The map screen** and **OCR** — both out of scope until decided.
- **The iOS deployment target.** The approved architecture says iOS 13; Flutter
  3.50.1 will not build below 15.0, and the project is at 15.0.
- **A dark palette.** `AppTheme.dark` returns the light theme.
