part of 'patient_request_list_page.dart';

/// The status filter chips under the title. Section-local: this row exists
/// only on this screen, so it does not earn a shared component yet.
class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({required this.selected, required this.onSelected});

  final RequestStatus? selected;
  final ValueChanged<RequestStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(RequestStatus?, String)>[
      (null, l10n.requestFilterAll),
      (RequestStatus.newRequest, l10n.requestFilterNew),
      (RequestStatus.delivered, l10n.requestFilterDelivered),
      (RequestStatus.cancelled, l10n.requestFilterCancelled),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < options.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            _FilterChip(
              label: options[i].$2,
              selected: options[i].$1 == selected,
              onTap: () => onSelected(options[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  // Measured from the filter pills in the export; no token sits at 32 or 18.
  static const double _pillHeight = 32;
  static const double _pillHorizontalPadding = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill,
        // The painted pill keeps its design height; the 48dp floor is the
        // finger target around it.
        child: Container(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.minTapTarget,
            minHeight: AppDimensions.minTapTarget,
          ),
          alignment: Alignment.center,
          child: Container(
            height: _pillHeight,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: _pillHorizontalPadding,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.actionPrimary : colors.surfaceWhite,
              borderRadius: AppRadius.pill,
              border: Border.all(
                color: selected ? Colors.transparent : colors.borderDefault,
              ),
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                style: AppTypography.bodySemiBold.copyWith(
                  color: selected ? colors.textOnDark : colors.textAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One request card: arrival time and countdown on the first row, the
/// prescription thumbnail with number and area, then the review action.
class _PatientRequestCard extends StatelessWidget {
  const _PatientRequestCard({
    required this.request,
    required this.since,
    required this.remaining,
    required this.expired,
    required this.onReview,
  });

  final PatientRequest request;
  final Duration since;
  final Duration remaining;
  final bool expired;
  final VoidCallback onReview;

  // Measured from the card in the design; no size token carries this height.
  static const double _thumbnailHeight = 52;

  String _countdownText(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Minutes for the first hour, then hours, then days.
  String _arrivalLabel(BuildContext context, Duration since) {
    final l10n = context.l10n;
    if (since.isNegative) {
      return l10n.requestMinutesAgo(0);
    }
    if (since.inMinutes < 60) {
      return l10n.requestMinutesAgo(since.inMinutes);
    }
    if (since.inHours < 24) {
      return l10n.requestHoursAgo(since.inHours);
    }
    return l10n.requestDaysAgo(since.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final distance = formatters.distance(
      RequestDistanceRule.safeKm(request.distanceKm) * 1000,
      metreUnit: l10n.requestDistanceMetre,
      kilometreUnit: l10n.requestDistanceKilometre,
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Wrap, not Row+Spacer: on a narrow card the countdown badge
          // drops under the arrival time instead of overflowing.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              Text(
                _arrivalLabel(context, since),
                style: AppTypography.captionSmall.copyWith(
                  color: colors.textGrey,
                ),
              ),
              if (request.status == RequestStatus.newRequest)
                if (expired)
                  _Badge(
                    label: l10n.requestResponseExpired,
                    background: colors.error.background,
                    foreground: colors.error.foreground,
                  )
                else
                  _Badge(
                    label: l10n.requestCountdownBadge(
                      _countdownText(remaining),
                    ),
                    background: colors.actionSecondary,
                    foreground: colors.textOnDark,
                  ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppNetworkImage(
                url: request.prescriptionImageUrl,
                width: AppSpacing.xxxxl,
                height: _thumbnailHeight,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.requestNumberLabel(request.id),
                      style: AppTypography.subtitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.requestAreaAndDistance(request.area, distance),
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton.filled(
            label: l10n.requestReviewPrescription,
            onPressed: onReview,
            size: AppButtonSize.medium,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      // widthFactor/heightFactor keep the pill compact inside the header Wrap;
      // a plain Center/alignment would expand it to the Wrap's full width.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          label,
          style: AppTypography.captionSmallSemiBold.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// The designed empty state: a title and one sentence, no illustration.
class _EmptyRequestsMessage extends StatelessWidget {
  const _EmptyRequestsMessage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return Align(
      alignment: const Alignment(0, 0.35),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.requestsEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.requestsEmptyMessage,
              textAlign: TextAlign.center,
              style: AppTypography.labelRegular.copyWith(
                color: colors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
