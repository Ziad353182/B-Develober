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

part 'patient_request_list_widgets.dart';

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
      // The shell's AppScaffold supplies the 16dp page margin; a second
      // padding here pushed the list to 32dp.
      applyHorizontalPadding: false,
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
              const SizedBox(height: AppSpacing.md),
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
            const SizedBox(height: AppSpacing.md),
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
