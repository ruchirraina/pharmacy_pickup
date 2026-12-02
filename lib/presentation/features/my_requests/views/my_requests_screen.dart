import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pharmacy_pickup/domain/models/pickup_reservation.dart';
import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/app_bar_actions.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/state_views.dart';
import '../view_models/my_requests_view_model.dart';

/// Screen 7: Lists all submitted in-store pickup reservations.
class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final requestsAsync = ref.watch(myRequestsViewModelProvider);

    return Scaffold(
      key: const Key('myRequestsScreen'),
      appBar: AppBar(
        title: Text(
          l10n.requestsTitle,
          key: const Key('myRequestsTitle'),
        ),
        actions: const [AppBarUtilityActions()],
      ),
      body: requestsAsync.when(
        loading: () => const LoadingStateView(),
        error: (error, _) => ErrorStateView(
          onRetry: () =>
              ref.read(myRequestsViewModelProvider.notifier).loadReservations(),
          subtitle: error.toString(),
        ),
        data: (reservations) {
          if (reservations.isEmpty) {
            return EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: l10n.emptyRequestsTitle,
              subtitle: l10n.emptyRequestsSubtitle,
              actionLabel: l10n.browseCatalogue,
              onAction: () => context.go('/catalogue'),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref
                .read(myRequestsViewModelProvider.notifier)
                .loadReservations(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reservations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _ReservationCard(
                reservation: reservations[index],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation});

  final PickupReservation reservation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final statusLabel = reservation.status == ReservationStatus.readyForPickup
        ? l10n.statusReadyForPickup
        : l10n.statusConfirmed;

    final formattedPickup = DateFormat.yMMMd(languageCode)
        .add_jm()
        .format(reservation.pickupDateTime);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.reservationIdLabel(reservation.id),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  backgroundColor: scheme.primaryContainer,
                  label: Text(
                    statusLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.customerLabel}: ${reservation.customerName} (${reservation.phoneNumber})',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.pickupAtLabel}: $formattedPickup',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 20),
            for (final item in reservation.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.product.localizedName(languageCode)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(CurrencyFormatter.formatInr(item.lineTotal)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.itemsCount(reservation.totalItemCount),
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatInr(reservation.totalInr),
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
