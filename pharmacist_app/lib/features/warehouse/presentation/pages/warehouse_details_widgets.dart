part of 'warehouse_details_page.dart';

/// The wide promo carousel under the search field. It renders whatever
/// [WarehouseDetails.promotions] carries — placeholder banners until real
/// promo data arrives through the same seam — with a dot per banner. The
/// first dot leads on the right in Arabic because the row follows the
/// ambient direction, matching the page order PageView uses there.
class _PromoCarousel extends StatefulWidget {
  const _PromoCarousel({required this.promotions});

  final List<WarehousePromo> promotions;

  @override
  State<_PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<_PromoCarousel>
    with WidgetsBindingObserver {
  // No dimension token covers a banner height; measured 152dp in the export.
  static const double _height = 152;
  static const Duration _autoAdvanceInterval = Duration(seconds: 4);

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;
  bool _touchPaused = false;
  bool _appResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery (reduced motion) and the modal route scope are
    // dependencies: re-evaluate the timer whenever either changes, so
    // toggling reduced motion or uncovering the page takes effect here
    // instead of only on the next rebuild that happens to occur.
    _syncTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncTimer();
  }

  @override
  void didUpdateWidget(_PromoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.promotions.length != oldWidget.promotions.length) {
      _index = 0;
      if (_controller.hasClients) {
        _controller.jumpToPage(0);
      }
      _restartTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  bool get _shouldAutoAdvance {
    if (!_appResumed || widget.promotions.length <= 1) {
      return false;
    }
    // Reduced motion means the carousel never moves on its own; the
    // pharmacist can still swipe it by hand.
    if (MediaQuery.disableAnimationsOf(context)) {
      return false;
    }
    // A covered page (another route on top) must not advance unseen.
    final route = ModalRoute.of(context);
    return route == null || route.isCurrent;
  }

  /// Starts the timer when it should run and stops it when it should
  /// not, without resetting the cadence of a timer already running.
  void _syncTimer() {
    if (!_shouldAutoAdvance) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(_autoAdvanceInterval, (_) {
      if (!mounted || _touchPaused || !_shouldAutoAdvance) {
        return;
      }
      final next = (_index + 1) % widget.promotions.length;
      _controller.animateToPage(
        next,
        duration: AppDurations.slow,
        curve: Curves.easeInOut,
      );
    });
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    _syncTimer();
  }

  bool _onScrollNotification(ScrollNotification notification) {
    // A user drag starts with dragDetails; the carousel's own animation
    // does not, and must not pause itself.
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _touchPaused = true;
    } else if (notification is ScrollEndNotification && _touchPaused) {
      _touchPaused = false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final promotions = widget.promotions;

    if (promotions.length == 1) {
      return AppNetworkImage(
        url: promotions.single.imageUrl,
        semanticLabel: promotions.single.semanticLabel,
        height: _height,
        width: double.infinity,
        borderRadius: AppRadius.card,
      );
    }

    return Column(
      children: <Widget>[
        NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: SizedBox(
            height: _height,
            child: PageView.builder(
              controller: _controller,
              itemCount: promotions.length,
              onPageChanged: (page) {
                if (_index != page) {
                  setState(() => _index = page);
                }
              },
              itemBuilder: (context, index) => AppNetworkImage(
                url: promotions[index].imageUrl,
                semanticLabel: promotions[index].semanticLabel,
                height: _height,
                width: double.infinity,
                borderRadius: AppRadius.card,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (var i = 0; i < promotions.length; i++) ...<Widget>[
              Container(
                key: ValueKey<String>('promo-dot-$i'),
                width: AppDimensions.pageDotSize,
                height: AppDimensions.pageDotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _index
                      ? colors.actionPrimary
                      : colors.borderDefault,
                ),
              ),
              if (i < promotions.length - 1)
                const SizedBox(width: AppSpacing.xxs),
            ],
          ],
        ),
      ],
    );
  }
}

/// The credit terms card: the warehouse decides the term off-platform, so
/// the card explains that and offers the activation request while the
/// credit rule allows one.
class _CreditCard extends StatelessWidget {
  const _CreditCard({required this.warehouse, required this.onRequestCredit});

  final Warehouse warehouse;
  final VoidCallback onRequestCredit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final status = warehouse.creditStatus;
    final canRequest = CreditRequestRule.canRequestCredit(status);

    final (badgeLabel, badgeStatus) = switch (status) {
      CreditStatus.notActivated => (
        l10n.creditNotActivatedForPharmacy,
        AppStatus.warning,
      ),
      CreditStatus.active => (l10n.creditBadgeActive, AppStatus.success),
      CreditStatus.requested => (l10n.creditBadgeRequested, AppStatus.info),
      CreditStatus.rejected => (l10n.creditBadgeRejected, AppStatus.error),
    };

    final title = Text(
      l10n.creditCardTitle,
      style: AppTypography.subtitle.copyWith(color: colors.textPrimary),
    );
    final pill = AppStatusPill.chip(label: badgeLabel, status: badgeStatus);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // The badge sits beside the title, as drawn. The widest pair
          // (title plus the not-activated pill) measured 224dp on device
          // at scale 1, so 232 keeps the row at 360 and 375; below that,
          // or scaled up until the pair no longer fits, it drops under
          // the title instead of overflowing the row.
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              if (constraints.maxWidth < 232 * scale) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    title,
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: pill,
                    ),
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: title),
                  const SizedBox(width: AppSpacing.sm),
                  // Sized to its label: sharing the free space with the
                  // title squeezed the English label into an ellipsis.
                  pill,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.creditCardDescription,
            textAlign: TextAlign.center,
            style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton.filled(
            label: l10n.creditRequestActivationAction,
            onPressed: canRequest ? onRequestCredit : null,
          ),
        ],
      ),
    );
  }
}

/// One product row: discount badge, Arabic name, active ingredient, the
/// low-stock note when the rule flags it, the discounted price per pack and
/// the add-to-cart action.
class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final WarehouseProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final warning = AppStatus.warning.resolve(context);
    final isLowStock = LowStockRule.isLowStock(product);
    final shownStock = LowStockRule.safeStockPacks(product);
    final discountPercent = DiscountPricingRule.effectiveDiscountPercent(
      product.discountPercent,
    );
    final price = DiscountPricingRule.discountedPriceForProduct(product);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      style: AppTypography.subtitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      product.activeIngredient,
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                    if (isLowStock && shownStock != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.warehouseLowStockNote(shownStock),
                        style: AppTypography.captionRegular.copyWith(
                          color: warning.foreground,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (discountPercent > 0) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                AppStatusPill.chip(
                  label: l10n.discountBadgeLabel(
                    _percentLabel(discountPercent),
                  ),
                  status: AppStatus.success,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              // The price cluster wraps instead of ellipsizing: on a narrow
              // card the currency suffix must stay visible, not be cut off.
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        '${formatters.amount(price)} ${l10n.currencyPoundShort}',
                        style: AppTypography.subtitleLarge.copyWith(
                          color: colors.textAccent,
                        ),
                      ),
                      Text(
                        l10n.pricePerPackSuffix,
                        style: AppTypography.captionRegular.copyWith(
                          color: colors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // No cart state owner exists yet, so the button renders
              // disabled until the cart lands instead of swallowing taps.
              AppButton.filled(
                label: l10n.addToCartAction,
                size: AppButtonSize.medium,
                expand: false,
                onPressed: null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _percentLabel(double percent) {
    // Rounded to one decimal so a backend percent like 12.36 never
    // renders as a long float on the badge.
    final rounded = (percent * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? rounded.round().toString()
        : rounded.toStringAsFixed(1);
  }
}
