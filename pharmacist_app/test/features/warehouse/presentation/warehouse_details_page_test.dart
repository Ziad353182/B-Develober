import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/cubits/warehouse_details/warehouse_details_cubit.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/warehouse_details_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import '../../../support/test_harness.dart';

/// Delegates to the seeded mock but fails every search, so a search failure
/// after a successful load can be observed on the page.
final class _FailingSearchRepository implements WarehouseRepository {
  _FailingSearchRepository(this._delegate);

  final WarehouseRepository _delegate;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId) =>
      _delegate.fetchWarehouseDetails(warehouseId);

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async {
    return const FailureResult(
      Failure.unexpected(debugMessage: 'search failed'),
    );
  }

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => _delegate.sendCreditActivationRequest(request);
}

/// Serves a long catalogue so list laziness can be observed: products far
/// below the fold must not be built until they scroll into view.
final class _ManyProductsRepository implements WarehouseRepository {
  static const int productCount = 128;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return Success(
      WarehouseDetails(
        warehouse: const Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[
          for (var i = 0; i < productCount; i++)
            WarehouseProduct(
              id: 'prod-$i',
              name: 'منتج رقم $i',
              activeIngredient: 'مادة فعالة',
              pricePerPack: 50,
              discountPercent: 0,
              stockPacks: 100,
            ),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Serves edge-shaped products: zero stock and a very large pack price.
final class _EdgeProductsRepository implements WarehouseRepository {
  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return const Success(
      WarehouseDetails(
        warehouse: Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[
          WarehouseProduct(
            id: 'prod-edge',
            name: 'منتج حدودي',
            activeIngredient: 'مادة فعالة',
            pricePerPack: 999999.99,
            discountPercent: 33,
            stockPacks: 0,
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Serves a product with a negative price and negative stock, so the
/// render path can be exercised with the shapes the rules now guard.
final class _NegativeEdgeRepository implements WarehouseRepository {
  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return const Success(
      WarehouseDetails(
        warehouse: Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[
          WarehouseProduct(
            id: 'prod-neg',
            name: 'منتج سالب',
            activeIngredient: 'مادة فعالة',
            pricePerPack: -50,
            discountPercent: 12.36,
            stockPacks: -3,
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Serves products whose discount percents are non-finite, so the badge
/// path can be exercised with the same shapes the pricing rule now guards.
final class _NonFiniteDiscountRepository implements WarehouseRepository {
  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return const Success(
      WarehouseDetails(
        warehouse: Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[
          WarehouseProduct(
            id: 'prod-inf',
            name: 'منتج خصم لا نهائي',
            activeIngredient: 'مادة فعالة',
            pricePerPack: 80,
            discountPercent: double.infinity,
            stockPacks: 50,
          ),
          WarehouseProduct(
            id: 'prod-nan',
            name: 'منتج خصم غير رقمي',
            activeIngredient: 'مادة فعالة',
            pricePerPack: 80,
            discountPercent: double.nan,
            stockPacks: 50,
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Serves a changeable number of placeholder promos, so a reload that
/// returns fewer banners can be observed on the already-open carousel.
final class _MutablePromoRepository implements WarehouseRepository {
  int promoCount = 3;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return Success(
      WarehouseDetails(
        warehouse: const Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: const <WarehouseProduct>[],
        promotions: <WarehousePromo>[
          for (var i = 0; i < promoCount; i++) WarehousePromo(id: 'promo-$i'),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Serves three placeholder promos so carousel paging can be observed.
final class _PromoRepository implements WarehouseRepository {
  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return const Success(
      WarehouseDetails(
        warehouse: Warehouse(
          id: 'wh-001',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        products: <WarehouseProduct>[],
        promotions: <WarehousePromo>[
          WarehousePromo(id: 'promo-1'),
          WarehousePromo(id: 'promo-2'),
          WarehousePromo(id: 'promo-3'),
        ],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async => const Success(<WarehouseProduct>[]);

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async => Success(request);
}

/// Never answers until the test completes [gate], so loading stays.
final class _PendingWarehouseRepository implements WarehouseRepository {
  final Completer<Result<WarehouseDetails>> gate =
      Completer<Result<WarehouseDetails>>();

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId) =>
      gate.future;

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) => throw UnimplementedError();

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => throw UnimplementedError();
}

/// Fails the first load, then stays pending: retry must show loading again.
final class _FailThenPendingWarehouseRepository implements WarehouseRepository {
  final Completer<Result<WarehouseDetails>> gate =
      Completer<Result<WarehouseDetails>>();
  int calls = 0;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    calls++;
    if (calls == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    return gate.future;
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) => throw UnimplementedError();

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadAppFonts);

  var creditTapCount = 0;

  Future<void> pumpWarehousePage(
    WidgetTester tester, {
    String warehouseId = MockWarehouseRepository.primaryWarehouseId,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: warehouseId,
          onRequestCredit: () async {
            creditTapCount += 1;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> searchFor(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField).first, query);
    // AppSearchField debounces for 400ms before firing onSearch.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    creditTapCount = 0;
    await resetDependencies();
    registerWarehouseModule();
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('shows header, banner, credit card and products', (tester) async {
    await pumpWarehousePage(tester);

    expect(find.text('مخزن النور الطبي'), findsOneWidget);
    expect(find.text('ابحث عن دواء'), findsOneWidget);

    expect(find.text('الشراء الآجل'), findsOneWidget);
    expect(find.text('غير مفعّل لصيدليتك'), findsOneWidget);
    expect(
      find.text(
        'اطلب من المخزن فتح الآجل لصيدليتك، المخزن هو اللي يحدد المدة '
        'والشروط، وبتتفقوا عليها خارج المنصة.',
      ),
      findsOneWidget,
    );
    expect(find.text('طلب تفعيل الآجل'), findsOneWidget);

    expect(find.text('منتجات المخزن'), findsOneWidget);
    expect(find.text('9 منتج'), findsOneWidget);

    // First products: name, ingredient, discount badge, discounted price.
    expect(find.text('باراسيتامول 500 مجم'), findsOneWidget);
    expect(find.text('أوميبرازول 20 مجم'), findsOneWidget);
    expect(find.text('خصم 10%'), findsOneWidget);
    expect(find.text('خصم 12.5%'), findsOneWidget);
    expect(find.text('76.50 ج.م'), findsOneWidget);
    expect(find.text('للعلبة'), findsWidgets);

    // Low-stock notes only where the rule flags the product.
    expect(find.text('متبقي 3 عبوة'), findsOneWidget);
    expect(find.text('متبقي 9 عبوة'), findsOneWidget);

    expect(find.text('أضف للسلة'), findsWidgets);
  });

  testWidgets('tapping credit activation reports the tap', (tester) async {
    await pumpWarehousePage(tester);

    await tester.ensureVisible(find.text('طلب تفعيل الآجل'));
    await tester.tap(find.text('طلب تفعيل الآجل'));
    await tester.pumpAndSettle();

    expect(creditTapCount, 1);
  });

  testWidgets('an active credit warehouse cannot request again', (
    tester,
  ) async {
    await pumpWarehousePage(
      tester,
      warehouseId: MockWarehouseRepository.activeWarehouseId,
    );

    expect(find.text('الآجل مفعّل'), findsOneWidget);

    await tester.ensureVisible(find.text('طلب تفعيل الآجل'));
    await tester.tap(find.text('طلب تفعيل الآجل'));
    await tester.pumpAndSettle();

    expect(creditTapCount, 0);
  });

  testWidgets('search filters products by Arabic name', (tester) async {
    await pumpWarehousePage(tester);

    await searchFor(tester, 'بارا');

    expect(find.text('باراسيتامول 500 مجم'), findsOneWidget);
    expect(find.text('أوميبرازول 20 مجم'), findsNothing);
  });

  testWidgets('search filters by active ingredient', (tester) async {
    await pumpWarehousePage(tester);

    await searchFor(tester, 'بانثينول');

    expect(find.text('كريم مرطب للبشرة'), findsOneWidget);
    expect(find.text('باراسيتامول 500 مجم'), findsNothing);
  });

  testWidgets('clearing the search shows every product again', (tester) async {
    await pumpWarehousePage(tester);

    await searchFor(tester, 'بارا');
    expect(find.text('أوميبرازول 20 مجم'), findsNothing);

    await searchFor(tester, '');

    expect(find.text('أوميبرازول 20 مجم'), findsOneWidget);
    expect(find.text('باراسيتامول 500 مجم'), findsOneWidget);
  });

  testWidgets('a search with no match shows the empty state', (tester) async {
    await pumpWarehousePage(tester);

    await searchFor(tester, 'غير موجود نهائيا');

    // The warehouse header stays visible above the honest empty result.
    expect(find.text('مخزن النور الطبي'), findsOneWidget);
    expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
    expect(find.text('باراسيتامول 500 مجم'), findsNothing);
  });

  testWidgets('a failed search keeps the catalogue and shows a banner', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _FailingSearchRepository(MockWarehouseRepository()),
    );
    registerWarehouseModule();

    await pumpWarehousePage(tester);
    await searchFor(tester, 'بارا');

    // Loaded content stays: header, search field and the products that
    // were on screen. The failure is a banner, not a blank error page.
    expect(find.text('مخزن النور الطبي'), findsOneWidget);
    expect(find.text('ابحث عن دواء'), findsOneWidget);
    expect(find.text('باراسيتامول 500 مجم'), findsOneWidget);
    expect(find.text('حدث خطأ غير متوقع.'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  Future<void> pumpAt375(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onRequestCredit: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('credit badge shares the title row at 375', (tester) async {
    await pumpAt375(tester);

    final titleRect = tester.getRect(find.text('الشراء الآجل'));
    final badgeRect = tester.getRect(find.text('غير مفعّل لصيدليتك'));
    expect(
      badgeRect.top < titleRect.bottom && titleRect.top < badgeRect.bottom,
      isTrue,
    );
  });

  testWidgets('banner, dots and product list match the export metrics', (
    tester,
  ) async {
    await pumpAt375(tester);

    final pageView = tester.getRect(find.byType(PageView));
    expect(pageView.height, 152);

    final dot = tester.getRect(find.byKey(const ValueKey('promo-dot-0')));
    expect(dot.top - pageView.bottom, AppSpacing.xs);

    final creditCard = find
        .ancestor(of: find.text('الشراء الآجل'), matching: find.byType(AppCard))
        .first;
    final creditRect = tester.getRect(creditCard);
    expect(creditRect.top - dot.bottom, AppSpacing.xxl);
    expect(
      tester.widget<AppCard>(creditCard).padding,
      const EdgeInsets.all(AppSpacing.md),
    );

    final headingRect = tester.getRect(find.text('منتجات المخزن'));
    expect(headingRect.top - creditRect.bottom, AppSpacing.lg);

    final firstProduct = find
        .ancestor(
          of: find.text('باراسيتامول 500 مجم'),
          matching: find.byType(AppCard),
        )
        .first;
    final secondProduct = find
        .ancestor(
          of: find.text('أوميبرازول 20 مجم'),
          matching: find.byType(AppCard),
        )
        .first;
    final firstRect = tester.getRect(firstProduct);
    final secondRect = tester.getRect(secondProduct);
    expect(firstRect.top - headingRect.bottom, AppSpacing.md);
    expect(secondRect.top - firstRect.bottom, AppSpacing.md);
    expect(
      tester.widget<AppCard>(firstProduct).padding,
      const EdgeInsets.all(AppSpacing.md),
    );

    final addButton = find.ancestor(
      of: find.text('أضف للسلة').first,
      matching: find.byType(AppButton),
    );
    expect(tester.widget<AppButton>(addButton).size, AppButtonSize.medium);
  });

  testWidgets('price amount comes before the per-pack suffix at 375', (
    tester,
  ) async {
    await pumpAt375(tester);

    final amount = tester.getRect(find.textContaining('ج.م').first);
    final suffix = tester.getRect(find.text('للعلبة').first);
    // RTL: the first item leads — rightmost on one line, or the first
    // run when the cluster wraps (the test font is wider than Cairo).
    expect(amount.left > suffix.left || amount.top < suffix.top, isTrue);
  });

  testWidgets('products below the fold are not built yet', (tester) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _ManyProductsRepository(),
    );
    registerWarehouseModule();
    await pumpAt375(tester);

    expect(find.text('منتج رقم 0'), findsOneWidget);
    expect(find.text('منتج رقم 127', skipOffstage: false), findsNothing);
  });

  testWidgets('non-finite discount percents render a clamped badge', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _NonFiniteDiscountRepository(),
    );
    registerWarehouseModule();
    await pumpAt375(tester);

    expect(tester.takeException(), isNull);
    // Infinity clamps to a full discount; NaN reads as no discount.
    expect(find.text('خصم 100%'), findsOneWidget);
    expect(find.textContaining('%'), findsOneWidget);
  });

  testWidgets('zero stock shows its note and a large price renders', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _EdgeProductsRepository(),
    );
    registerWarehouseModule();
    await pumpAt375(tester);

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('متبقي 0 عبوة'));
    await tester.pumpAndSettle();
    expect(find.text('متبقي 0 عبوة'), findsOneWidget);
    expect(find.textContaining('ج.م'), findsWidgets);
  });

  testWidgets('negative price, stock and long percent render guarded', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _NegativeEdgeRepository(),
    );
    registerWarehouseModule();
    await pumpAt375(tester);

    expect(tester.takeException(), isNull);
    // Price clamps at zero, stock reads as zero packs, and the badge
    // percent rounds to one decimal instead of showing 12.36.
    expect(find.textContaining('0.00 ج.م'), findsOneWidget);
    expect(find.textContaining('-'), findsNothing);
    expect(find.text('متبقي 0 عبوة'), findsOneWidget);
    expect(find.text('خصم 12.4%'), findsOneWidget);
  });

  testWidgets('a single promo renders without a carousel or dots', (
    tester,
  ) async {
    final repository = _MutablePromoRepository()..promoCount = 1;
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(repository);
    registerWarehouseModule();
    await pumpAt375(tester);

    expect(find.text('مخزن النور الطبي'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.byKey(const ValueKey('promo-dot-0')), findsNothing);
  });

  testWidgets('english locale renders both warehouse page strings', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onRequestCredit: () async {},
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search for a medicine'), findsOneWidget);
    expect(find.text('Warehouse products'), findsOneWidget);
    expect(find.text('Credit purchase'), findsOneWidget);
    expect(find.textContaining('EGP'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpPromoPage(
    WidgetTester tester, {
    bool reducedMotion = false,
  }) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(_PromoRepository());
    registerWarehouseModule();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final page = WarehouseDetailsPage(
      warehouseId: MockWarehouseRepository.primaryWarehouseId,
      onRequestCredit: () async {},
    );
    await tester.pumpWidget(
      testHarness(
        reducedMotion
            ? Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: true),
                  child: page,
                ),
              )
            : page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Color dotColor(WidgetTester tester, int index) {
    final container = tester.widget<Container>(
      // Offstage too: a covered page keeps its dots in the tree.
      find.byKey(ValueKey<String>('promo-dot-$index'), skipOffstage: false),
    );
    return (container.decoration! as BoxDecoration).color!;
  }

  testWidgets('promo carousel shows RTL dots with the first active', (
    tester,
  ) async {
    await pumpPromoPage(tester);

    expect(find.byType(PageView), findsOneWidget);
    expect(dotColor(tester, 0), isNot(dotColor(tester, 1)));
    expect(dotColor(tester, 1), dotColor(tester, 2));

    // Arabic reads right to left, so the first dot leads on the right.
    final first = tester.getRect(find.byKey(const ValueKey('promo-dot-0')));
    final second = tester.getRect(find.byKey(const ValueKey('promo-dot-1')));
    expect(first.center.dx, greaterThan(second.center.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('promo carousel advances on its timer and wraps around', (
    tester,
  ) async {
    await pumpPromoPage(tester);
    final firstColor = dotColor(tester, 0);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 1), firstColor);
    expect(dotColor(tester, 0), isNot(firstColor));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 2), firstColor);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 0), firstColor);
  });

  testWidgets('touching the promo carousel pauses its timer', (tester) async {
    await pumpPromoPage(tester);
    final firstColor = dotColor(tester, 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
    );
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));

    // Held down, the carousel must not advance underneath the finger.
    expect(dotColor(tester, 0), firstColor);

    await gesture.up();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 1), firstColor);
  });

  testWidgets('reduced motion never auto-advances the promo carousel', (
    tester,
  ) async {
    await pumpPromoPage(tester, reducedMotion: true);
    final firstColor = dotColor(tester, 0);

    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    expect(dotColor(tester, 0), firstColor);
  });

  testWidgets('backgrounding pauses the promo timer until resumed', (
    tester,
  ) async {
    await pumpPromoPage(tester);
    final firstColor = dotColor(tester, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 0), firstColor);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 1), firstColor);
  });

  testWidgets('a covered page does not auto-advance its carousel', (
    tester,
  ) async {
    await pumpPromoPage(tester);
    final firstColor = dotColor(tester, 0);

    final context = tester.element(find.byType(WarehouseDetailsPage));
    // Not awaited: the push future completes only when the cover pops.
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (context) => const SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 0), firstColor);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 1), firstColor);
  });

  testWidgets('turning reduced motion on mid-page stops auto-advance', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(_PromoRepository());
    registerWarehouseModule();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    Widget page(bool reducedMotion) {
      return Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducedMotion),
          child: WarehouseDetailsPage(
            warehouseId: MockWarehouseRepository.primaryWarehouseId,
            onRequestCredit: () async {},
          ),
        ),
      );
    }

    await tester.pumpWidget(testHarness(page(false)));
    await tester.pumpAndSettle();
    final firstColor = dotColor(tester, 0);

    await tester.pumpWidget(testHarness(page(true)));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    expect(dotColor(tester, 0), firstColor);
  });

  testWidgets('leaving the page cancels the promo timer', (tester) async {
    await pumpPromoPage(tester);

    await tester.pumpWidget(testHarness(const SizedBox.shrink()));
    await tester.pump(const Duration(seconds: 10));

    expect(tester.takeException(), isNull);
  });

  testWidgets('a reload with fewer promos returns the carousel to page 0', (
    tester,
  ) async {
    final repository = _MutablePromoRepository();
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(repository);
    registerWarehouseModule();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onRequestCredit: () async {
            repository.promoCount = 2;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final firstColor = dotColor(tester, 0);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(dotColor(tester, 2), firstColor);

    await tester.ensureVisible(find.text('طلب تفعيل الآجل'));
    await tester.tap(find.text('طلب تفعيل الآجل'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(dotColor(tester, 0), firstColor);
    final pageView = find.descendant(
      of: find.byType(PageView),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(pageView.first).position;
    expect(position.pixels / position.viewportDimension, 0);
  });

  testWidgets('a warehouse with no promos shows no carousel slot', (
    tester,
  ) async {
    await pumpWarehousePage(
      tester,
      warehouseId: MockWarehouseRepository.activeWarehouseId,
    );

    expect(find.byType(PageView), findsNothing);
    expect(find.byKey(const ValueKey('promo-dot-0')), findsNothing);
  });

  Future<void> registerWarehouseRepository(
    WarehouseRepository repository,
  ) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<WarehouseRepository>(repository)
      ..registerFactory<WarehouseDetailsCubit>(
        () => WarehouseDetailsCubit(serviceLocator<WarehouseRepository>()),
      );
  }

  Future<void> pumpWarehouseAt(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onRequestCredit: () async {},
        ),
        freshApp: true,
      ),
    );
  }

  testWidgets('loading shows the skeleton scaffold, loaded shows none', (
    tester,
  ) async {
    final repository = _PendingWarehouseRepository();
    await registerWarehouseRepository(repository);

    await pumpWarehouseAt(tester, 390);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);

    repository.gate.complete(
      await MockWarehouseRepository().fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('مخزن النور الطبي'), findsOneWidget);
  });

  testWidgets('error shows no skeleton and retry returns to it', (
    tester,
  ) async {
    final repository = _FailThenPendingWarehouseRepository();
    await registerWarehouseRepository(repository);

    await pumpWarehouseAt(tester, 390);
    await tester.pumpAndSettle();

    final l10n = await loadLocalizations(const Locale('ar'));
    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text(l10n.actionRetry), findsOneWidget);

    await tester.tap(find.text(l10n.actionRetry));
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);

    repository.gate.complete(
      await MockWarehouseRepository().fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      ),
    );
    await tester.pumpAndSettle();
  });

  for (final width in <double>[360, 375]) {
    testWidgets('skeleton cards match loaded card heights at $width', (
      tester,
    ) async {
      Future<List<double>> cardHeights(WarehouseRepository repository) async {
        await registerWarehouseRepository(repository);
        await pumpWarehouseAt(tester, width);
        await tester.pump();
        final cards = find.byType(AppCard);
        return <double>[
          tester.getSize(cards.at(0)).height,
          tester.getSize(cards.at(1)).height,
        ];
      }

      final pending = _PendingWarehouseRepository();
      final skeletonHeights = await cardHeights(pending);
      pending.gate.complete(
        await MockWarehouseRepository().fetchWarehouseDetails(
          MockWarehouseRepository.primaryWarehouseId,
        ),
      );

      final loadedHeights = await cardHeights(MockWarehouseRepository());

      expect(skeletonHeights[0], closeTo(loadedHeights[0], 2));
      expect(skeletonHeights[1], closeTo(loadedHeights[1], 2));
    });
  }
}
