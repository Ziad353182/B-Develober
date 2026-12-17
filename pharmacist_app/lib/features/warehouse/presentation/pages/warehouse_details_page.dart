import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/di/service_locator.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/error/failure_message_resolver.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/warehouse.dart';
import '../../domain/warehouse_rules.dart';
import '../cubits/warehouse_details/warehouse_details_cubit.dart';

part 'warehouse_details_widgets.dart';

/// Screen 01 (Section 7): one warehouse, its credit card and its products.
/// The search field stays fixed under the header; the banner, credit card
/// and products scroll below it.
class WarehouseDetailsPage extends StatefulWidget {
  const WarehouseDetailsPage({
    required this.warehouseId,
    required this.onRequestCredit,
    this.onBackToHome,
    super.key,
  });

  final String warehouseId;

  /// Where back lands when this page is the root of a cold deep link and
  /// there is nothing under it to pop to. Supplied by the router; null when
  /// the page is pumped alone, where back keeps its usual meaning.
  final VoidCallback? onBackToHome;

  /// Opens the credit activation form for this warehouse. Supplied by the
  /// router so this page stays testable without a navigation stack. Completes
  /// when the form route is popped, so the status can be refreshed.
  final Future<void> Function() onRequestCredit;

  @override
  State<WarehouseDetailsPage> createState() => _WarehouseDetailsPageState();
}

class _WarehouseDetailsPageState extends State<WarehouseDetailsPage> {
  late final WarehouseDetailsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = serviceLocator<WarehouseDetailsCubit>()..load(widget.warehouseId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openCreditRequest() async {
    await widget.onRequestCredit();
    if (!mounted) {
      return;
    }
    // Sending the request changes the warehouse's credit status in the
    // repository; reload so the card does not keep the old status and button.
    await _cubit.load(widget.warehouseId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehouseDetailsCubit, WarehouseDetailsState>(
      bloc: _cubit,
      builder: (context, state) {
        // Search keeps the loaded state on screen, so every state here
        // either carries details or is the initial load or its error.
        // A failed search after a load stays on the content scaffold with
        // a banner; the full-page error is only for a failed first load.
        return switch (state) {
          WarehouseDetailsLoaded(
            :final details,
            :final visibleProducts,
            :final searchFailure,
          ) =>
            _contentScaffold(
              details,
              visibleProducts,
              isSearchEmpty: false,
              searchFailure: searchFailure,
            ),
          WarehouseDetailsSearchEmpty(:final details, :final searchFailure) =>
            _contentScaffold(
              details,
              const <WarehouseProduct>[],
              isSearchEmpty: true,
              searchFailure: searchFailure,
            ),
          WarehouseDetailsError(:final failure) => AppScaffold(
            onBack: widget.onBackToHome,
            body: AppMessageState.forFailure(
              failure: failure,
              context: context,
              onRetry: () => _cubit.retry(),
            ),
          ),
          _ => _skeletonScaffold(),
        };
      },
    );
  }

  // The loaded scaffold's shape with placeholder data, so the search field,
  // banners, credit card and products land where the skeleton stood.
  Widget _skeletonScaffold() {
    final l10n = context.l10n;

    return AppScaffold(
      onBack: widget.onBackToHome,
      body: AppSkeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppSearchField(
              hint: l10n.warehouseSearchHint,
              onSearch: (_) {},
              enabled: false,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                physics: const NeverScrollableScrollPhysics(),
                children: <Widget>[
                  const _PromoCarousel(
                    promotions: <WarehousePromo>[
                      WarehousePromo(id: 'promo-1'),
                      WarehousePromo(id: 'promo-2'),
                      WarehousePromo(id: 'promo-3'),
                      WarehousePromo(id: 'promo-4'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _CreditCard(
                    warehouse: const Warehouse(
                      id: 'wh-000',
                      name: 'مخزن النور الطبي',
                      distanceKm: 6.2,
                      coversArea: 'القاهرة والجيزة',
                      creditStatus: CreditStatus.notActivated,
                    ),
                    onRequestCredit: () {},
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.warehouseProductsTitle,
                          style: AppTypography.subtitleLarge.copyWith(
                            color: context.appColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        l10n.warehouseProductsCount(3),
                        style: AppTypography.captionRegular.copyWith(
                          color: context.appColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < 3; i++) ...<Widget>[
                    const _ProductCard(
                      product: WarehouseProduct(
                        id: 'prod-000',
                        name: 'باراسيتامول 500 مجم',
                        activeIngredient: 'باراسيتامول',
                        pricePerPack: 45,
                        discountPercent: 0,
                        stockPacks: 120,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contentScaffold(
    WarehouseDetails details,
    List<WarehouseProduct> visibleProducts, {
    required bool isSearchEmpty,
    Failure? searchFailure,
  }) {
    final l10n = context.l10n;

    return AppScaffold(
      title: details.warehouse.name,
      onBack: widget.onBackToHome,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSearchField(
            hint: l10n.warehouseSearchHint,
            onSearch: _cubit.search,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              children: <Widget>[
                if (searchFailure != null) ...<Widget>[
                  AppStatusBanner(
                    message: const FailureMessageResolver().resolve(
                      searchFailure,
                      l10n,
                    ),
                    status: AppStatus.error,
                    actionLabel: l10n.actionRetry,
                    onActionPressed: _cubit.retry,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (details.promotions.isNotEmpty) ...<Widget>[
                  _PromoCarousel(promotions: details.promotions),
                  const SizedBox(height: AppSpacing.xxl),
                ],
                _CreditCard(
                  warehouse: details.warehouse,
                  onRequestCredit: _openCreditRequest,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.warehouseProductsTitle,
                        style: AppTypography.subtitleLarge.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      l10n.warehouseProductsCount(details.products.length),
                      style: AppTypography.captionRegular.copyWith(
                        color: context.appColors.textGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (isSearchEmpty)
                  SizedBox(
                    height: 320,
                    child: AppMessageState.empty(
                      title: l10n.warehouseSearchEmptyTitle,
                      message: l10n.warehouseSearchEmptyMessage,
                    ),
                  )
                else
                  for (final product in visibleProducts) ...<Widget>[
                    _ProductCard(product: product),
                    const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
