import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/di/service_locator.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import '../../domain/patient_request_rules.dart';
import '../cubits/patient_request_list/patient_request_list_cubit.dart';

/// Screen 01/02: the prescription requests awaiting a pharmacy reply.
///
/// One page owns both the loaded list and its empty state, because the design
/// draws the empty state on this same screen: same title, same filter chips,
/// only the cards are replaced by the empty message.
class PatientRequestListPage extends StatefulWidget {
  const PatientRequestListPage({required this.onReviewRequest, super.key});

  /// Opens the details screen for a request. Supplied by the router so this
  /// page stays testable without a navigation stack.
  final ValueChanged<String> onReviewRequest;

  @override
  State<PatientRequestListPage> createState() => _PatientRequestListPageState();
}

class _PatientRequestListPageState extends State<PatientRequestListPage> {
  late final PatientRequestListCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = serviceLocator<PatientRequestListCubit>()..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      title: l10n.requestsTitle,
      body: BlocBuilder<PatientRequestListCubit, PatientRequestListState>(
        bloc: _cubit,
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _FilterChipsRow(
                selected: _filterOf(state),
                onSelected: (status) => _cubit.filterByStatus(status),
              ),
              Expanded(child: _stateBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  RequestStatus? _filterOf(PatientRequestListState state) => switch (state) {
    PatientRequestListInitial() => null,
    PatientRequestListLoading(:final statusFilter) => statusFilter,
    PatientRequestListLoaded(:final statusFilter) => statusFilter,
    PatientRequestListEmpty(:final statusFilter) => statusFilter,
    PatientRequestListError(:final statusFilter) => statusFilter,
  };

  // A placeholder request shaped like a typical first row, so the skeleton
  // cards wrap and stack exactly where the loaded cards will land.
  PatientRequest _skeletonRequest() {
    final now = DateTime.now();
    return PatientRequest(
      id: 'req-000',
      createdAt: now.subtract(const Duration(minutes: 28)),
      responseDeadline: now.add(const Duration(minutes: 42)),
      area: 'مدينة نصر',
      distanceKm: 1.8,
      status: RequestStatus.newRequest,
    );
  }

  Widget _stateBody(BuildContext context, PatientRequestListState state) {
    return switch (state) {
      PatientRequestListInitial() || PatientRequestListLoading() => AppSkeleton(
        child: ListView.separated(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          itemCount: 3,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final request = _skeletonRequest();
            return _PatientRequestCard(
              request: request,
              since: _cubit.sinceCreated(request),
              remaining: _cubit.remainingFor(request),
              expired: _cubit.hasExpired(request),
              onReview: () {},
            );
          },
        ),
      ),
      PatientRequestListLoaded(:final requests) => ListView.separated(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        itemCount: requests.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => _PatientRequestCard(
          request: requests[index],
          since: _cubit.sinceCreated(requests[index]),
          remaining: _cubit.remainingFor(requests[index]),
          expired: _cubit.hasExpired(requests[index]),
          onReview: () => widget.onReviewRequest(requests[index].id),
        ),
      ),
      PatientRequestListEmpty() => const _EmptyRequestsMessage(),
      PatientRequestListError(:final failure) => AppMessageState.forFailure(
        failure: failure,
        context: context,
        onRetry: () => _cubit.retry(),
      ),
    };
  }
}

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
            if (i > 0) const SizedBox(width: AppSpacing.xs),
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.actionPrimary : colors.surfaceWhite,
              borderRadius: AppRadius.pill,
              border: selected ? null : Border.all(color: colors.borderDefault),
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
  static const double _thumbnailHeight = 56;

  String _countdownText(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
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
                l10n.requestMinutesAgo(
                  since.inMinutes < 0 ? 0 : since.inMinutes,
                ),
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
                      style: AppTypography.subtitleLarge.copyWith(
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      child: Text(
        label,
        style: AppTypography.captionSmallSemiBold.copyWith(color: foreground),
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
