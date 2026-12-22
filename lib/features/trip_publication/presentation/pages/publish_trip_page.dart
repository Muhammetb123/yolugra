import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../../init/dependency_injection.dart';
import '../bloc/publish_trip_cubit.dart';
import '../widgets/comfort_step.dart';
import '../widgets/price_step.dart';
import '../widgets/review_fact.dart';
import '../widgets/review_step.dart';
import '../widgets/route_step.dart';
import '../widgets/schedule_step.dart';
import '../widgets/vehicle_step.dart';

@RoutePage()
class PublishTripPage extends StatelessWidget {
  const PublishTripPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => PublishTripCubit(sl(), sl())..loadVehicles(), child: const _PublishView());
}

String issueText(AppLocalizations l, PublishIssue issue, {int? seats}) => switch (issue) {
  PublishIssue.routeIncomplete => l.validationRouteIncomplete,
  PublishIssue.duplicateStop => l.validationSameStops,
  PublishIssue.departurePast => l.validationDepartureFuture,
  PublishIssue.durationRange => l.validationDuration,
  PublishIssue.noVehicle => l.validationVehicle,
  PublishIssue.seatsOverVehicle => l.validationSeatsVehicle(seats ?? 0),
  PublishIssue.priceRange => l.validationPrice,
};

String _stepTitle(AppLocalizations l, PublishStep step) => switch (step) {
  PublishStep.route => l.publishStepRoute,
  PublishStep.schedule => l.publishStepSchedule,
  PublishStep.vehicle => l.publishStepVehicle,
  PublishStep.comfort => l.publishStepComfort,
  PublishStep.price => l.publishStepPrice,
  PublishStep.review => l.publishStepReview,
};

class _PublishView extends StatelessWidget {
  const _PublishView();

  /// Shows issues and failures, sends an overlap back to the schedule, and opens the trip
  /// once it is published.
  static void _onState(BuildContext context, PublishTripState s) {
    final l = context.l10n;
    if (s.issue != null) showMessage(context, issueText(l, s.issue!, seats: s.maxSeats));
    if (s.submitStatus == LoadStatus.failure && s.error != null) {
      showError(context, s.error!);
      // An overlap needs a different date or time.
      if (s.error is AppException && (s.error as AppException).code == 'TRIP_OVERLAP') {
        context.read<PublishTripCubit>().goTo(PublishStep.schedule);
      }
    }
    if (s.submitStatus == LoadStatus.success && s.published != null) {
      showMessage(context, l.publishSuccess);
      final id = s.published!.id;
      context.read<PublishTripCubit>().reset();
      context.router.push(TripManageRoute(tripId: id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<PublishTripCubit, PublishTripState>(
      listenWhen: (a, b) => a.issue != b.issue || a.submitStatus != b.submitStatus,
      listener: _onState,
      builder: (context, s) {
        final cubit = context.read<PublishTripCubit>();
        final index = PublishStep.values.indexOf(s.step);
        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.back();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: index > 0 ? IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: cubit.back) : null,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_stepTitle(l, s.step)),
                  Text(
                    l.publishStepOf(index + 1, PublishStep.values.length),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.skyTint),
                  ),
                ],
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: StepProgress(current: index + 1, total: PublishStep.values.length),
                ),
              ),
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(s.step),
                child: switch (s.step) {
                  PublishStep.route => const RouteStep(),
                  PublishStep.schedule => const ScheduleStep(),
                  PublishStep.vehicle => const VehicleStep(),
                  PublishStep.comfort => const ComfortStep(),
                  PublishStep.price => const PriceStep(),
                  PublishStep.review => const ReviewStep(),
                },
              ),
            ),
            bottomNavigationBar: _BottomBar(
              isLast: s.step == PublishStep.review,
              loading: s.submitStatus == LoadStatus.loading,
            ),
          ),
        );
      },
    );
  }
}

/// The next button; on the last step a note that all is checked and the publish button.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.isLast, required this.loading});

  final bool isLast;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<PublishTripCubit>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLast) ...[
              Center(
                child: ReviewFact(icon: Icons.check_rounded, text: l.publishReady, muted: true),
              ),
              const SizedBox(height: 12),
            ],
            PrimaryButton(
              label: isLast ? l.publishSubmit : l.commonNext,
              icon: isLast ? Icons.check_rounded : null,
              iconAlignment: IconAlignment.end,
              loading: loading,
              onPressed: isLast ? cubit.submit : cubit.next,
            ),
          ],
        ),
      ),
    );
  }
}
